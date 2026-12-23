import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import '../../app/app_controller.dart';
import '../../app/theme/playlist_theme.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../core/widgets/music_widgets.dart';
import '../collections/collection_screen.dart';

void openPlayer(BuildContext context, AppController controller) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PlayerScreen(controller: controller),
    ),
  );
}

/// Interactive Clay Queue bottom sheet supporting live drag-to-reorder,
/// swipe/tap removal, clear upcoming, shuffle/repeat toggles, and save as collection.
Future<void> showQueueSheet(
  BuildContext context,
  AppController controller,
) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _QueueSheet(controller: controller),
  );
}

class _QueueSheet extends StatelessWidget {
  const _QueueSheet({required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final audio = controller.audio;
        return FractionallySizedBox(
          heightFactor: 0.82,
          child: ClaySurface(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(34)),
            color: clay.canvas,
            depth: 1.2,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              children: [
                // Pill drag handle
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: clay.muted.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Playing Queue',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Drag songs to reorder on the fly',
                            style: TextStyle(color: clay.muted, fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                    ClayIconButton(
                      icon: Icons.close_rounded,
                      tooltip: 'Close queue',
                      size: 40,
                      iconSize: 20,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (audio == null)
                  Expanded(
                    child: Center(
                      child: EmptyCard(
                        icon: Icons.queue_music_rounded,
                        title: 'Queue is empty',
                        description:
                            'Start playing a song or add tracks to build your queue.',
                        action: 'Done',
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: StreamBuilder<List<MediaItem>>(
                      stream: audio.queue,
                      initialData: audio.queue.value,
                      builder: (context, queueSnap) {
                        final items = queueSnap.data ?? const <MediaItem>[];
                        return StreamBuilder<PlaybackState>(
                          stream: audio.playbackState,
                          initialData: audio.playbackState.value,
                          builder: (context, stateSnap) {
                            final state = stateSnap.data;
                            final currentIndex = state?.queueIndex ?? -1;
                            final upcomingCount =
                                currentIndex >= 0 && currentIndex < items.length
                                ? items.length - currentIndex - 1
                                : 0;

                            if (items.isEmpty) {
                              return Center(
                                child: EmptyCard(
                                  icon: Icons.queue_music_rounded,
                                  title: 'Your queue is quiet',
                                  description:
                                      'Tap any song or use “Play next” and “Add to queue” from your library.',
                                  action: 'Got it',
                                  onPressed: () => Navigator.pop(context),
                                ),
                              );
                            }

                            return Column(
                              children: [
                                // Quick queue action bar
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      ClayPill(
                                        selected:
                                            controller.preferences.shuffle,
                                        icon: Icons.shuffle_rounded,
                                        label: controller.preferences.shuffle
                                            ? 'Shuffle On'
                                            : 'Shuffle',
                                        onTap: () => controller.perform(
                                          () => controller.setPreferences(
                                            controller.preferences.copyWith(
                                              shuffle: !controller
                                                  .preferences
                                                  .shuffle,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      ClayPill(
                                        selected:
                                            controller.preferences.repeat != 0,
                                        icon: controller.preferences.repeat == 2
                                            ? Icons.repeat_one_rounded
                                            : Icons.repeat_rounded,
                                        label: [
                                          'Repeat Off',
                                          'Repeat All',
                                          'Repeat One',
                                        ][controller.preferences.repeat],
                                        onTap: () => controller.perform(
                                          () => controller.setPreferences(
                                            controller.preferences.copyWith(
                                              repeat:
                                                  (controller
                                                          .preferences
                                                          .repeat +
                                                      1) %
                                                  3,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      ClayPill(
                                        icon: Icons.bookmark_add_outlined,
                                        label: 'Save as playlist',
                                        onTap: () async {
                                          final name = await collectionName(
                                            context,
                                          );
                                          if (name != null) {
                                            await controller.perform(
                                              () => controller
                                                  .saveQueueAsCollection(name),
                                            );
                                          }
                                        },
                                      ),
                                      if (upcomingCount > 0) ...[
                                        const SizedBox(width: 8),
                                        ClayPill(
                                          icon: Icons.clear_all_rounded,
                                          label: 'Clear up next',
                                          onTap: controller.clearUpcoming,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${items.length} song${items.length == 1 ? '' : 's'} in queue',
                                        style: TextStyle(
                                          color: clay.muted,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                      if (upcomingCount > 0)
                                        Text(
                                          '$upcomingCount up next',
                                          style: TextStyle(
                                            color: clay.accent,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: ReorderableListView.builder(
                                    itemCount: items.length,
                                    onReorderItem: (oldIndex, newIndex) =>
                                        controller.moveQueueItem(
                                          oldIndex,
                                          newIndex,
                                        ),
                                    itemBuilder: (context, index) {
                                      final item = items[index];
                                      final isCurrent = index == currentIndex;
                                      return Padding(
                                        key: ValueKey('${item.id}_$index'),
                                        padding: const EdgeInsets.only(
                                          bottom: 10,
                                        ),
                                        child: ClaySurface(
                                          radius: 20,
                                          depth: isCurrent ? 0.95 : 0.65,
                                          color: isCurrent
                                              ? Color.lerp(
                                                  clay.surface,
                                                  clay.accentSoft,
                                                  0.24,
                                                )
                                              : clay.surface,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 8,
                                          ),
                                          child: Row(
                                            children: [
                                              ReorderableDragStartListener(
                                                index: index,
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 4,
                                                      ),
                                                  child: Icon(
                                                    Icons
                                                        .drag_indicator_rounded,
                                                    color: clay.muted,
                                                    size: 20,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              CoverArt(
                                                path: item.artUri?.toFilePath(),
                                                size: 44,
                                                radius: 13,
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: GestureDetector(
                                                  behavior:
                                                      HitTestBehavior.opaque,
                                                  onTap: () async {
                                                    await audio.skipToQueueItem(
                                                      index,
                                                    );
                                                    await audio.play();
                                                  },
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          if (isCurrent) ...[
                                                            Icon(
                                                              Icons
                                                                  .graphic_eq_rounded,
                                                              size: 15,
                                                              color:
                                                                  clay.accent,
                                                            ),
                                                            const SizedBox(
                                                              width: 5,
                                                            ),
                                                          ],
                                                          Expanded(
                                                            child: Text(
                                                              item.title,
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800,
                                                                color: isCurrent
                                                                    ? clay.accent
                                                                    : clay.ink,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        item.artist ??
                                                            'Unknown artist',
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          color: clay.muted,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              IconButton(
                                                tooltip: 'Remove from queue',
                                                icon: Icon(
                                                  Icons.close_rounded,
                                                  size: 18,
                                                  color: clay.muted,
                                                ),
                                                onPressed: () => controller
                                                    .removeQueueItemAt(index),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          leadingWidth: 64,
          leading: Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Center(
              child: ClayIconButton(
                icon: Icons.keyboard_arrow_down_rounded,
                tooltip: 'Back',
                size: 42,
                iconSize: 24,
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          centerTitle: true,
          title: const ClayPill(
            icon: Icons.album_rounded,
            label: 'NOW PLAYING',
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          ),
          actions: [
            StreamBuilder<List<MediaItem>>(
              stream: controller.audio?.queue,
              initialData: controller.audio?.queue.value ?? const [],
              builder: (context, snap) => ClayIconButton(
                icon: Icons.queue_music_rounded,
                tooltip: 'Queue',
                size: 42,
                iconSize: 20,
                badgeCount: (snap.data?.length ?? 0) > 0
                    ? snap.data!.length
                    : null,
                onPressed: () => showQueueSheet(context, controller),
              ),
            ),
            const SizedBox(width: 16),
          ],
        ),
        body: AppBackground(
          controller: controller,
          child: StreamBuilder<MediaItem?>(
            stream: controller.audio?.mediaItem,
            initialData: controller.audio?.mediaItem.value,
            builder: (context, trackSnapshot) {
              final track = trackSnapshot.data;
              if (track == null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: EmptyCard(
                      icon: Icons.album_rounded,
                      title: 'Give your day a soundtrack',
                      description:
                          'Choose a song from your library to start listening.',
                      action: 'Back to your music',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                );
              }
              return StreamBuilder<PlaybackState>(
                stream: controller.audio!.playbackState,
                initialData: controller.audio!.playbackState.value,
                builder: (context, stateSnapshot) {
                  final state = stateSnapshot.data!;
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(24, 14, 24, 40),
                        children: [
                          Center(
                            child: LayoutBuilder(
                              builder: (_, constraints) => Vinyl(
                                size: (constraints.maxWidth * .74).clamp(
                                  150,
                                  270,
                                ),
                                artwork: track.artUri?.toFilePath(),
                                playing: state.playing,
                                reduceMotion:
                                    controller.preferences.reduceMotion,
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            track.title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            track.artist ?? 'Unknown artist',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: clay.muted,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Utility pill row — clean, balanced placement
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (controller.findTrack(track.id) != null) ...[
                                ClayPill(
                                  icon: Icons.favorite_border_rounded,
                                  label: 'Add to playlist',
                                  onTap: () => addTrackToCollection(
                                    context,
                                    controller,
                                    track.id,
                                  ),
                                ),
                                const SizedBox(width: 10),
                              ],
                              ClayPill(
                                icon: Icons.queue_music_rounded,
                                label:
                                    'Queue (${controller.audio!.queue.value.length})',
                                onTap: () =>
                                    showQueueSheet(context, controller),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          // Clay progress slider pod
                          ClaySurface(
                            radius: 24,
                            depth: 0.75,
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                            child: StreamBuilder<Duration>(
                              stream: controller.audio!.player.positionStream,
                              initialData: controller.audio!.player.position,
                              builder: (context, positionSnapshot) {
                                final duration =
                                    track.duration ?? Duration.zero;
                                final position =
                                    positionSnapshot.data ?? Duration.zero;
                                final max = duration.inMilliseconds.toDouble();
                                return Column(
                                  children: [
                                    Slider(
                                      value: position.inMilliseconds
                                          .toDouble()
                                          .clamp(0, max > 0 ? max : 1),
                                      max: max > 0 ? max : 1,
                                      label: timeLabel(position),
                                      onChanged: max > 0
                                          ? (v) => controller.audio!.seek(
                                              Duration(milliseconds: v.round()),
                                            )
                                          : null,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            timeLabel(position),
                                            style: TextStyle(
                                              color: clay.muted,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 12,
                                            ),
                                          ),
                                          Text(
                                            timeLabel(duration),
                                            style: TextStyle(
                                              color: clay.muted,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Symmetrical 5-button Clay Transport Dock
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              ClayIconButton(
                                tooltip: 'Shuffle',
                                selected: controller.preferences.shuffle,
                                size: 46,
                                iconSize: 20,
                                icon: Icons.shuffle_rounded,
                                onPressed: () => controller.perform(
                                  () => controller.setPreferences(
                                    controller.preferences.copyWith(
                                      shuffle: !controller.preferences.shuffle,
                                    ),
                                  ),
                                ),
                              ),
                              ClayIconButton(
                                tooltip: 'Previous',
                                size: 54,
                                iconSize: 28,
                                icon: Icons.skip_previous_rounded,
                                onPressed: controller.audio!.skipToPrevious,
                              ),
                              ClayIconButton(
                                tooltip: state.playing ? 'Pause' : 'Play',
                                size: 74,
                                iconSize: 38,
                                accented: true,
                                icon: state.playing
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                onPressed: state.playing
                                    ? controller.audio!.pause
                                    : controller.audio!.play,
                              ),
                              ClayIconButton(
                                tooltip: 'Next',
                                size: 54,
                                iconSize: 28,
                                icon: Icons.skip_next_rounded,
                                onPressed: controller.audio!.skipToNext,
                              ),
                              ClayIconButton(
                                tooltip:
                                    'Repeat: ${['off', 'all', 'one'][controller.preferences.repeat]}',
                                selected: controller.preferences.repeat != 0,
                                size: 46,
                                iconSize: 20,
                                icon: controller.preferences.repeat == 2
                                    ? Icons.repeat_one_rounded
                                    : Icons.repeat_rounded,
                                onPressed: () => controller.perform(
                                  () => controller.setPreferences(
                                    controller.preferences.copyWith(
                                      repeat:
                                          (controller.preferences.repeat + 1) %
                                          3,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (state.processingState ==
                                  AudioProcessingState.loading ||
                              state.processingState ==
                                  AudioProcessingState.buffering)
                            const Padding(
                              padding: EdgeInsets.only(top: 18),
                              child: LinearProgressIndicator(),
                            ),
                          if (state.processingState ==
                              AudioProcessingState.error)
                            Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: ClaySurface(
                                padding: const EdgeInsets.all(14),
                                radius: 18,
                                child: Text(
                                  state.errorMessage ??
                                      'Playback failed. Try another song.',
                                  style: TextStyle(color: clay.danger),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          const SizedBox(height: 28),
                          // Up Next preview clay card
                          StreamBuilder<List<MediaItem>>(
                            stream: controller.audio!.queue,
                            initialData: controller.audio!.queue.value,
                            builder: (context, qSnap) {
                              final items = qSnap.data ?? const <MediaItem>[];
                              final currentIndex = state.queueIndex ?? -1;
                              final upcoming =
                                  currentIndex >= 0 &&
                                      currentIndex + 1 < items.length
                                  ? items.sublist(currentIndex + 1)
                                  : const <MediaItem>[];
                              return ClaySurface(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.queue_music_rounded,
                                          size: 18,
                                          color: clay.accent,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'UP NEXT',
                                            style: TextStyle(
                                              fontSize: 12,
                                              letterSpacing: 1.4,
                                              fontWeight: FontWeight.w800,
                                              color: clay.muted,
                                            ),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () => showQueueSheet(
                                            context,
                                            controller,
                                          ),
                                          child: const Text('Manage'),
                                        ),
                                      ],
                                    ),
                                    if (upcoming.isEmpty)
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 10,
                                        ),
                                        child: Text(
                                          'End of queue. Use “Play next” or “Add to queue” on any track to keep the music flowing.',
                                          style: TextStyle(
                                            color: clay.muted,
                                            fontSize: 13,
                                          ),
                                        ),
                                      )
                                    else
                                      for (
                                        var idx = 0;
                                        idx < upcoming.length.clamp(0, 4);
                                        idx++
                                      )
                                        ListTile(
                                          dense: true,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 4,
                                              ),
                                          leading: CoverArt(
                                            path: upcoming[idx].artUri
                                                ?.toFilePath(),
                                            size: 40,
                                            radius: 12,
                                          ),
                                          title: Text(
                                            upcoming[idx].title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          subtitle: Text(
                                            upcoming[idx].artist ?? '',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          trailing: Icon(
                                            Icons.play_arrow_rounded,
                                            color: clay.accent,
                                          ),
                                          onTap: () async {
                                            await controller.audio!
                                                .skipToQueueItem(
                                                  currentIndex + 1 + idx,
                                                );
                                            await controller.audio!.play();
                                          },
                                        ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key, required this.controller});
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    return StreamBuilder<MediaItem?>(
      stream: controller.audio?.mediaItem,
      initialData: controller.audio?.mediaItem.value,
      builder: (context, snapshot) {
        final track = snapshot.data;
        if (track == null) return const SizedBox.shrink();
        return Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: ClayTap(
                onTap: () => openPlayer(context, controller),
                child: ClaySurface(
                  radius: 26,
                  depth: 1.0,
                  color: clay.surfaceElevated,
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          CoverArt(
                            path: track.artUri?.toFilePath(),
                            size: 44,
                            radius: 14,
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  track.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5,
                                    color: clay.ink,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  track.artist ?? 'Unknown artist',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: clay.muted,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StreamBuilder<PlaybackState>(
                            stream: controller.audio!.playbackState,
                            initialData: controller.audio!.playbackState.value,
                            builder: (_, state) {
                              final playing = state.data?.playing ?? false;
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ClayIconButton(
                                    tooltip: playing ? 'Pause' : 'Play',
                                    size: 38,
                                    iconSize: 21,
                                    accented: true,
                                    icon: playing
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    onPressed: playing
                                        ? controller.audio!.pause
                                        : controller.audio!.play,
                                  ),
                                  const SizedBox(width: 6),
                                  ClayIconButton(
                                    tooltip: 'Next',
                                    size: 36,
                                    iconSize: 19,
                                    icon: Icons.skip_next_rounded,
                                    onPressed: controller.audio!.skipToNext,
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      StreamBuilder<Duration>(
                        stream: controller.audio!.player.positionStream,
                        builder: (_, position) => ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            minHeight: 3.5,
                            backgroundColor: clay.surfaceRecessed,
                            valueColor: AlwaysStoppedAnimation(clay.accent),
                            value:
                                track.duration == null ||
                                    track.duration!.inMilliseconds == 0
                                ? 0
                                : ((position.data?.inMilliseconds ?? 0) /
                                          track.duration!.inMilliseconds)
                                      .clamp(0, 1),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
