import 'dart:async';
import 'dart:io';
import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';
import '../../features/library/track.dart';
import '../music_providers/music_provider.dart';
import '../platform_widgets/platform_bridge.dart';
import 'queue_plan.dart';

class PlaylistAudioHandler extends BaseAudioHandler {
  PlaylistAudioHandler(this.resolve) {
    player.playbackEventStream.listen((_) => _broadcast());
    player.playerStateStream.listen((_) {
      _broadcast();
      _maybeRecordCurrent();
    });
    player.currentIndexStream.listen((_) {
      _publishItem();
      _maybeRecordCurrent();
    });
    player.durationStream.listen((_) => _publishItem());
    player.errorStream.listen(
      (e) => _error(
        'This file cannot be played. Try another file or import it again.',
      ),
    );
  }

  final String Function(String) resolve;
  final AudioPlayer player = AudioPlayer();
  final errors = StreamController<String>.broadcast();
  final played = StreamController<MediaItem>.broadcast();
  bool _loading = false;
  int _loadGeneration = 0;
  String? _lastRecordedKey;
  String? _widgetSnapshot;

  Future<void> initialize() async {
    final session = await AudioSession.instance;
    // just_audio handles focus interruptions, ducking and becoming-noisy events.
    await session.configure(const AudioSessionConfiguration.music());
    _broadcast();
  }

  void _error(String message) {
    errors.add(message);
    playbackState.add(
      playbackState.value.copyWith(
        processingState: AudioProcessingState.error,
        playing: false,
        errorCode: 1,
        errorMessage: message,
      ),
    );
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      _error(
        'Playback failed. Check that the audio file is supported and available.',
      );
    }
  }

  MediaItem _toMediaItem(Track t) => MediaItem(
    id: t.id,
    title: t.title,
    artist: t.artist,
    duration: t.durationMs == null
        ? null
        : Duration(milliseconds: t.durationMs!),
    artUri: t.artwork == null ? null : Uri.file(resolve(t.artwork!)),
    extras: {'artworkRel': t.artwork},
  );

  Future<AudioSource> _toAudioSource(Track t, MediaItem item) async {
    final provider = LocalMusicProvider(resolve);
    return AudioSource.uri(await provider.playbackUri(t), tag: item);
  }

  Future<List<Track>> _availableLocal(List<Track> tracks) async {
    final available = <Track>[];
    for (final track in tracks) {
      if (track.source == TrackSource.local &&
          await File(resolve(track.sourceId)).exists()) {
        available.add(track);
      }
    }
    return available;
  }

  Future<void> loadTracks(List<Track> tracks, {String? selectedId}) async {
    if (_loading) return;
    _loading = true;
    try {
      final available = await _availableLocal(tracks);
      if (available.length != tracks.length) {
        errors.add(
          'Some tracks are missing or unavailable and were left out of the queue.',
        );
      }
      final plan = QueuePlan(available, selectedId: selectedId);
      if (plan.tracks.isEmpty) {
        errors.add(
          'No available local songs. Import audio files to get started.',
        );
        return;
      }
      if (selectedId != null && !plan.tracks.any((t) => t.id == selectedId)) {
        errors.add(
          'That file is missing. Remove it from the library and import it again.',
        );
        return;
      }
      await player.pause();
      final items = plan.tracks.map(_toMediaItem).toList();
      queue.add(items);
      final sources = <AudioSource>[];
      for (var i = 0; i < plan.tracks.length; i++) {
        sources.add(await _toAudioSource(plan.tracks[i], items[i]));
      }
      _loadGeneration++;
      _lastRecordedKey = null;
      await player.setAudioSources(sources, initialIndex: plan.initialIndex);
      _publishItem();
      await play();
    } catch (_) {
      await player.stop();
      _error(
        'Could not open this audio file. It may be damaged or use an unsupported format.',
      );
    } finally {
      _loading = false;
    }
  }

  /// Inserts a song right after the currently playing song (or starts playback
  /// immediately if the queue is empty).
  Future<bool> playNext(Track track) async {
    if (_loading) return false;
    final available = await _availableLocal([track]);
    if (available.isEmpty) {
      errors.add('That file is missing and could not be queued.');
      return false;
    }
    if (queue.value.isEmpty) {
      await loadTracks(available, selectedId: track.id);
      return true;
    }
    var ok = false;
    await _guard(() async {
      final item = _toMediaItem(track);
      final source = await _toAudioSource(track, item);
      final current = [...queue.value];
      final insertAt = QueuePlan.insertNextIndex(
        player.currentIndex,
        current.length,
      );
      current.insert(insertAt, item);
      queue.add(current);
      await player.insertAudioSource(insertAt, source);
      _broadcast();
      ok = true;
    });
    return ok;
  }

  /// Appends one or more songs to the end of the active queue (or starts
  /// playback if the queue is currently empty).
  Future<int> enqueueTracks(List<Track> tracks) async {
    if (_loading) return 0;
    final available = await _availableLocal(tracks);
    if (available.isEmpty) {
      errors.add('No available local songs could be added to the queue.');
      return 0;
    }
    if (queue.value.isEmpty) {
      await loadTracks(available);
      return available.length;
    }
    var added = 0;
    await _guard(() async {
      final newItems = available.map(_toMediaItem).toList();
      final sources = <AudioSource>[];
      for (var i = 0; i < available.length; i++) {
        sources.add(await _toAudioSource(available[i], newItems[i]));
      }
      queue.add([...queue.value, ...newItems]);
      await player.addAudioSources(sources);
      _broadcast();
      added = available.length;
    });
    return added;
  }

  /// Live-reorders a track inside the active queue without interrupting audio.
  /// Expects [newIndex] as the post-removal destination index (matching
  /// Flutter's `ReorderableListView.onReorderItem`).
  Future<void> moveQueueItem(int oldIndex, int newIndex) => _guard(() async {
    final current = [...queue.value];
    if (oldIndex < 0 || oldIndex >= current.length) return;
    final target = newIndex.clamp(0, current.length - 1);
    if (oldIndex == target) return;
    final moved = current.removeAt(oldIndex);
    current.insert(target, moved);
    queue.add(current);
    await player.moveAudioSource(oldIndex, target);
    _publishItem();
  });

  /// Removes a single entry from the active queue.
  @override
  Future<void> removeQueueItemAt(int index) => _guard(() async {
    final current = [...queue.value];
    if (index < 0 || index >= current.length) return;
    if (current.length == 1) {
      await stop();
      await player.clearAudioSources();
      queue.add(const []);
      mediaItem.add(null);
      _broadcast();
      return;
    }
    current.removeAt(index);
    queue.add(current);
    await player.removeAudioSourceAt(index);
    _publishItem();
  });

  /// Clears all tracks queued after the currently playing song.
  Future<int> clearUpcoming() async {
    var removed = 0;
    await _guard(() async {
      final current = [...queue.value];
      final range = QueuePlan.upcomingRange(
        player.currentIndex,
        current.length,
      );
      if (range == null) return;
      final (start, end) = range;
      removed = end - start;
      current.removeRange(start, end);
      queue.add(current);
      await player.removeAudioSourceRange(start, end);
      _broadcast();
    });
    return removed;
  }

  void _maybeRecordCurrent() {
    if (!player.playing ||
        player.processingState == ProcessingState.completed) {
      return;
    }
    final i = player.currentIndex;
    if (i == null || i < 0 || i >= queue.value.length) return;
    final item = queue.value[i];
    final key = '$_loadGeneration|$i|${item.id}';
    if (key == _lastRecordedKey) return;
    _lastRecordedKey = key;
    played.add(item);
  }

  void _publishItem() {
    final i = player.currentIndex;
    if (i != null && i >= 0 && i < queue.value.length) {
      final item = queue.value[i].copyWith(
        duration: player.duration ?? queue.value[i].duration,
      );
      mediaItem.add(item);
    } else if (queue.value.isEmpty) {
      mediaItem.add(null);
    }
    _broadcast();
  }

  void _broadcast() {
    final isPlaying =
        player.playing && player.processingState != ProcessingState.completed;
    playbackState.add(
      PlaybackState(
        controls: [
          MediaControl.skipToPrevious,
          isPlaying ? MediaControl.pause : MediaControl.play,
          MediaControl.skipToNext,
          MediaControl.stop,
        ],
        androidCompactActionIndices: const [0, 1, 2],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        processingState:
            AudioProcessingState.values[player.processingState.index],
        playing: isPlaying,
        updatePosition: player.position,
        bufferedPosition: player.bufferedPosition,
        speed: player.speed,
        queueIndex: player.currentIndex,
        shuffleMode: player.shuffleModeEnabled
            ? AudioServiceShuffleMode.all
            : AudioServiceShuffleMode.none,
        repeatMode: switch (player.loopMode) {
          LoopMode.off => AudioServiceRepeatMode.none,
          LoopMode.one => AudioServiceRepeatMode.one,
          LoopMode.all => AudioServiceRepeatMode.all,
        },
      ),
    );
    final item = mediaItem.value;
    final signature = '${item?.id}|$isPlaying|${item?.artUri}';
    if (signature != _widgetSnapshot) {
      _widgetSnapshot = signature;
      unawaited(
        PlatformBridge.updateWidget(
          title: item?.title ?? 'Your music lives here',
          artist: item?.artist ?? 'Open Playlist to choose a song',
          playing: isPlaying,
          artwork: item?.artUri?.toFilePath(),
        ),
      );
    }
  }

  @override
  Future<void> play() => _guard(() async {
    if (queue.value.isEmpty) return;
    if (player.processingState == ProcessingState.completed) {
      await player.seek(Duration.zero);
    }
    // play completes when playback ends; commands must return immediately.
    unawaited(
      player.play().catchError(
        (Object _) =>
            _error('Unable to play this song. Try another audio file.'),
      ),
    );
  });

  @override
  Future<void> pause() => _guard(player.pause);

  @override
  Future<void> stop() => _guard(() async {
    await player.stop();
    await super.stop();
  });

  @override
  Future<void> seek(Duration position) => _guard(() => player.seek(position));

  @override
  Future<void> skipToQueueItem(int index) => _guard(() async {
    if (index >= 0 && index < queue.value.length) {
      await player.seek(Duration.zero, index: index);
    }
  });

  Future<void> _skip(bool forward) => _guard(() async {
    if (!forward && player.position > const Duration(seconds: 3)) {
      await player.seek(Duration.zero);
      return;
    }
    final order = player.effectiveIndices;
    final next = QueuePlan.neighbor(
      order,
      player.currentIndex ?? 0,
      forward: forward,
      wrap: player.loopMode == LoopMode.all,
    );
    if (next != null) await player.seek(Duration.zero, index: next);
  });

  @override
  Future<void> skipToNext() => _skip(true);

  @override
  Future<void> skipToPrevious() => _skip(false);

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) =>
      _guard(() async {
        if (shuffleMode != AudioServiceShuffleMode.none) await player.shuffle();
        await player.setShuffleModeEnabled(
          shuffleMode != AudioServiceShuffleMode.none,
        );
        _broadcast();
      });

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) =>
      _guard(() async {
        await player.setLoopMode(switch (repeatMode) {
          AudioServiceRepeatMode.one => LoopMode.one,
          AudioServiceRepeatMode.all ||
          AudioServiceRepeatMode.group => LoopMode.all,
          _ => LoopMode.off,
        });
        _broadcast();
      });
}
