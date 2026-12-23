import 'dart:async';
import 'dart:io';
import 'dart:ui' show ImmutableBuffer, ImageDescriptor;
import 'package:audio_service/audio_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import '../features/library/track.dart';
import '../features/collections/collection.dart';
import '../features/customize/preferences.dart';
import '../features/history/history_entry.dart';
import '../services/audio/playlist_audio_handler.dart';
import '../services/storage/library_store.dart';
import '../services/platform_widgets/platform_bridge.dart';

class AppController extends ChangeNotifier {
  AppController(this.store, LibraryData data, {this.audio})
    : tracks = [...data.tracks],
      collections = [...data.collections],
      preferences = data.preferences,
      history = [...data.history] {
    _playedSub = audio?.played.stream.listen((item) {
      unawaited(recordPlayedMediaItem(item));
    });
  }

  static const int maxHistoryEntries = 200;

  final LibraryStore store;
  final PlaylistAudioHandler? audio;
  List<Track> tracks;
  List<MusicCollection> collections;
  Preferences preferences;
  List<HistoryEntry> history;
  bool importing = false;
  final messages = StreamController<String>.broadcast();
  StreamSubscription<MediaItem>? _playedSub;

  String resolve(String path) => store.resolve(path);

  Future<void> save() => store.write(
    LibraryData(
      tracks: tracks,
      collections: collections,
      preferences: preferences,
      history: history,
    ),
  );

  Future<void> perform(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      messages.add(
        'Could not save this change. Check free storage and try again.',
      );
    }
  }

  Track? findTrack(String id) {
    for (final t in tracks) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<void> recordPlay(Track track, {DateTime? at}) async {
    final entry = HistoryEntry(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      trackId: track.id,
      title: track.title,
      artist: track.artist,
      artwork: track.artwork,
      playedAt: at ?? DateTime.now(),
    );
    await _insertHistoryEntry(entry);
  }

  Future<void> recordPlayedMediaItem(MediaItem item) async {
    final match = findTrack(item.id);
    final artworkRel = match?.artwork ?? item.extras?['artworkRel'] as String?;
    final entry = HistoryEntry(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      trackId: item.id,
      title: match?.title ?? item.title,
      artist: match?.artist ?? item.artist ?? 'Unknown artist',
      artwork: artworkRel,
      playedAt: DateTime.now(),
    );
    await _insertHistoryEntry(entry);
  }

  Future<void> _insertHistoryEntry(HistoryEntry entry) async {
    final next = [entry, ...history];
    if (next.length > maxHistoryEntries) {
      next.removeRange(maxHistoryEntries, next.length);
    }
    history = next;
    notifyListeners();
    try {
      await save();
    } catch (_) {
      // History persistence failure shouldn't interrupt active playback.
    }
  }

  Future<void> removeHistoryEntry(String id) async {
    final old = history;
    history = history.where((h) => h.id != id).toList();
    notifyListeners();
    try {
      await save();
    } catch (_) {
      history = old;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> clearHistory() async {
    final old = history;
    history = const [];
    notifyListeners();
    try {
      await save();
    } catch (_) {
      history = old;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> importSongs() async {
    if (importing) return;
    importing = true;
    notifyListeners();
    var count = 0, failed = 0;
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'm4a', 'aac', 'wav', 'flac', 'ogg', 'opus'],
      );
      if (result.isEmpty) return;
      for (final selected in result) {
        try {
          if (await selected.length() == 0) {
            failed++;
            continue;
          }
          final relative = await store.importStream(
            selected.readAsByteStream(),
            selected.name,
            'audio',
          );
          final metadata = await PlatformBridge.metadata(resolve(relative));
          String? artwork;
          final bytes = metadata['artwork'];
          if (bytes is Uint8List && bytes.isNotEmpty) {
            artwork = p.join(
              'artwork',
              '${DateTime.now().microsecondsSinceEpoch}.jpg',
            );
            final file = File(resolve(artwork));
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes, flush: true);
          }
          String value(String key, String fallback) {
            final text = metadata[key] as String?;
            return text == null || text.trim().isEmpty ? fallback : text;
          }

          final track = Track(
            id: '${DateTime.now().microsecondsSinceEpoch}',
            title: value('title', p.basenameWithoutExtension(selected.name)),
            artist: value('artist', 'Unknown artist'),
            sourceId: relative,
            artwork: artwork,
            durationMs: metadata['durationMs'] as int?,
          );
          tracks = [...tracks, track];
          try {
            await save();
          } catch (_) {
            tracks = tracks.where((t) => t.id != track.id).toList();
            rethrow;
          }
          count++;
        } catch (_) {
          failed++;
        }
      }
      messages.add(
        '$count song${count == 1 ? '' : 's'} imported${failed > 0 ? ' · $failed could not be imported. Check file access and storage.' : ''}',
      );
    } catch (_) {
      messages.add(
        'The file picker could not open. Allow access to the selected files and try again.',
      );
    } finally {
      importing = false;
      notifyListeners();
    }
  }

  Future<String?> pickImage() async {
    final result = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
    );
    if (result == null) return null;
    final relative = await store.importStream(
      result.readAsByteStream(),
      result.name,
      'images',
    );
    final path = resolve(relative);
    final buffer = await ImmutableBuffer.fromFilePath(path);
    try {
      final descriptor = await ImageDescriptor.encoded(buffer);
      descriptor.dispose();
    } finally {
      buffer.dispose();
    }
    return relative;
  }

  Future<void> setPreferences(Preferences value) async {
    final old = preferences;
    preferences = value;
    notifyListeners();
    try {
      await save();
    } catch (_) {
      preferences = old;
      notifyListeners();
      rethrow;
    }
    if (value.shuffle != old.shuffle) {
      await audio?.setShuffleMode(
        value.shuffle
            ? AudioServiceShuffleMode.all
            : AudioServiceShuffleMode.none,
      );
    }
    if (value.repeat != old.repeat) {
      await audio?.setRepeatMode(
        [
          AudioServiceRepeatMode.none,
          AudioServiceRepeatMode.all,
          AudioServiceRepeatMode.one,
        ][value.repeat],
      );
    }
  }

  Future<void> setViewMode(PlaylistViewMode mode) =>
      perform(() => setPreferences(preferences.copyWith(viewMode: mode)));

  Future<void> setUserName(String name) => perform(
    () => setPreferences(preferences.copyWith(userName: name.trim())),
  );

  Future<void> putCollection(MusicCollection value) async {
    if (value.name.trim().isEmpty) {
      throw ArgumentError('A collection needs a name.');
    }
    final old = collections;
    collections = [value, ...collections.where((c) => c.id != value.id)];
    try {
      await save();
    } catch (_) {
      collections = old;
      rethrow;
    }
    notifyListeners();
  }

  Future<void> deleteCollection(String id) async {
    final old = collections;
    collections = collections.where((c) => c.id != id).toList();
    try {
      await save();
    } catch (_) {
      collections = old;
      rethrow;
    }
    notifyListeners();
  }

  Future<void> removeTrack(String id) async {
    final oldTracks = tracks, oldCollections = collections;
    tracks = tracks.where((t) => t.id != id).toList();
    collections = collections
        .map(
          (c) =>
              c.copyWith(trackIds: c.trackIds.where((t) => t != id).toList()),
        )
        .toList();
    try {
      await save();
    } catch (_) {
      tracks = oldTracks;
      collections = oldCollections;
      rethrow;
    }
    // Active playback retains its snapshot until another queue is chosen.
    notifyListeners();
  }

  List<Track> collectionTracks(MusicCollection c) => [
    for (final id in c.trackIds) ...tracks.where((t) => t.id == id),
  ];

  bool _ensureAudio() {
    if (audio != null) return true;
    messages.add(
      'Audio is unavailable on this device. Restart the app to try again.',
    );
    return false;
  }

  Future<void> play(
    List<Track> queue, {
    String? selectedId,
    bool? shuffle,
  }) async {
    if (!_ensureAudio()) return;
    if (shuffle != null && shuffle != preferences.shuffle) {
      await perform(
        () => setPreferences(preferences.copyWith(shuffle: shuffle)),
      );
    }
    await audio!.loadTracks(queue, selectedId: selectedId);
  }

  Future<void> playNext(Track track) async {
    if (!_ensureAudio()) return;
    final ok = await audio!.playNext(track);
    if (ok) messages.add('Playing “${track.title}” next');
  }

  Future<void> enqueue(Track track) async {
    if (!_ensureAudio()) return;
    final added = await audio!.enqueueTracks([track]);
    if (added > 0) messages.add('Added “${track.title}” to queue');
  }

  Future<void> enqueueAll(List<Track> items, {String? label}) async {
    if (!_ensureAudio() || items.isEmpty) return;
    final added = await audio!.enqueueTracks(items);
    if (added > 0) {
      messages.add(
        label != null
            ? 'Queued $added song${added == 1 ? '' : 's'} from $label'
            : 'Added $added song${added == 1 ? '' : 's'} to queue',
      );
    }
  }

  Future<void> moveQueueItem(int oldIndex, int newIndex) async {
    if (!_ensureAudio()) return;
    await audio!.moveQueueItem(oldIndex, newIndex);
  }

  Future<void> removeQueueItemAt(int index) async {
    if (!_ensureAudio()) return;
    await audio!.removeQueueItemAt(index);
  }

  Future<void> clearUpcoming() async {
    if (!_ensureAudio()) return;
    final removed = await audio!.clearUpcoming();
    if (removed > 0) {
      messages.add('Cleared $removed upcoming song${removed == 1 ? '' : 's'}');
    }
  }

  Future<void> saveQueueAsCollection(String name) async {
    final items = audio?.queue.value ?? const <MediaItem>[];
    final ids = <String>[];
    for (final item in items) {
      if (tracks.any((t) => t.id == item.id) && !ids.contains(item.id)) {
        ids.add(item.id);
      }
    }
    await putCollection(
      MusicCollection(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
        trackIds: ids,
      ),
    );
    messages.add('Saved queue as “${name.trim()}”');
  }

  @override
  void dispose() {
    _playedSub?.cancel();
    messages.close();
    super.dispose();
  }
}
