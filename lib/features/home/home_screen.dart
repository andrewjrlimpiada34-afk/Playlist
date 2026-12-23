import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import '../../app/app_controller.dart';
import '../../app/theme/playlist_theme.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../core/widgets/music_widgets.dart';
import '../collections/collection_screen.dart';
import '../player/player_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onNavigate,
    required this.onEditName,
  });

  final AppController controller;
  final ValueChanged<int> onNavigate;
  final VoidCallback onEditName;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    final info = timeOfDayGreeting();
    final name = controller.preferences.displayName;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 176),
      children: [
        // Personalized greeting badge (tappable to edit user's name)
        Align(
          alignment: Alignment.centerLeft,
          child: ClayPill(
            icon: info.icon,
            label: '${info.greeting}, $name',
            onTap: onEditName,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          ),
        ),
        const SizedBox(height: 14),
        const PageHeading(
          'Stay a little.\nListen a lot.',
          'Your music. Your mood. Your space.',
        ),
        // Hero Now Playing / Welcome Clay Card
        ClaySurface(
          radius: 30,
          depth: 1.05,
          padding: const EdgeInsets.all(22),
          child: StreamBuilder<MediaItem?>(
            stream: controller.audio?.mediaItem,
            initialData: controller.audio?.mediaItem.value,
            builder: (context, snapshot) {
              final item = snapshot.data;
              return StreamBuilder<PlaybackState>(
                stream: controller.audio?.playbackState,
                initialData: controller.audio?.playbackState.value,
                builder: (context, stateSnap) {
                  final playing = stateSnap.data?.playing ?? false;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            item == null
                                ? Icons.auto_awesome_rounded
                                : Icons.graphic_eq_rounded,
                            size: 16,
                            color: clay.accent,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item == null
                                  ? 'IN YOUR OWN LITTLE WORLD'
                                  : playing
                                  ? 'NOW PLAYING'
                                  : 'PAUSED',
                              style: TextStyle(
                                fontSize: 10.5,
                                letterSpacing: 1.5,
                                fontWeight: FontWeight.w800,
                                color: clay.muted,
                              ),
                            ),
                          ),
                          if (item != null)
                            ClayIconButton(
                              icon: playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              tooltip: playing ? 'Pause' : 'Play',
                              size: 42,
                              iconSize: 22,
                              accented: true,
                              onPressed: playing
                                  ? controller.audio?.pause
                                  : controller.audio?.play,
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          if (item != null) ...[
                            CoverArt(
                              path: item.artUri?.toFilePath(),
                              size: 68,
                              radius: 20,
                            ),
                            const SizedBox(width: 14),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item?.title ??
                                      'Find your next\nfavorite moment.',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineMedium,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item?.artist ??
                                      'Start with the songs that feel like you.',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: clay.muted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: ClayButton(
                              expanded: true,
                              compact: true,
                              icon: item == null
                                  ? Icons.library_music_rounded
                                  : Icons.album_rounded,
                              label: item == null
                                  ? 'Explore library'
                                  : 'Open player',
                              onPressed: item == null
                                  ? () => onNavigate(1)
                                  : () => openPlayer(context, controller),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ClayButton(
                              expanded: true,
                              compact: true,
                              primary: false,
                              icon: item == null
                                  ? Icons.add_rounded
                                  : Icons.queue_music_rounded,
                              label: item == null
                                  ? (controller.importing
                                        ? 'Importing…'
                                        : 'Import songs')
                                  : 'View queue',
                              onPressed: item == null
                                  ? (controller.importing
                                        ? null
                                        : controller.importSongs)
                                  : () => showQueueSheet(context, controller),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        // Balanced 3-pod Quick Actions Row
        Row(
          children: [
            Expanded(
              child: _QuickPod(
                icon: Icons.add_rounded,
                label: controller.importing ? 'Importing' : 'Import',
                onTap: controller.importing ? null : controller.importSongs,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickPod(
                icon: Icons.history_rounded,
                label: 'History',
                badge: controller.history.isEmpty
                    ? null
                    : '${controller.history.length}',
                onTap: () => onNavigate(3),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickPod(
                icon: Icons.palette_rounded,
                label: 'Themes',
                onTap: () => onNavigate(4),
              ),
            ),
          ],
        ),
        // Recently Played Preview Strip
        if (controller.history.isNotEmpty) ...[
          const SizedBox(height: 26),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recently played',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              TextButton(
                onPressed: () => onNavigate(3),
                child: const Text('See all'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 152,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: controller.history.take(8).length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final entry = controller.history[index];
                final track = controller.findTrack(entry.trackId);
                return SizedBox(
                  width: 124,
                  child: ClayTap(
                    onTap: () {
                      if (track != null) {
                        controller.play([track], selectedId: track.id);
                      } else {
                        controller.messages.add(
                          'This song is no longer in your library.',
                        );
                      }
                    },
                    child: ClaySurface(
                      radius: 22,
                      depth: 0.78,
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: CoverArt(
                              path: entry.artwork == null
                                  ? null
                                  : controller.resolve(entry.artwork!),
                              size: 74,
                              radius: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            entry.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                              color: clay.ink,
                            ),
                          ),
                          Text(
                            relativeTimeLabel(entry.playedAt),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: clay.muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        const SizedBox(height: 26),
        Row(
          children: [
            Expanded(
              child: Text(
                'Your collections',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            TextButton(
              onPressed: () => onNavigate(2),
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (controller.collections.isEmpty)
          EmptyCard(
            icon: Icons.favorite_border_rounded,
            title: 'Every mood needs a mix',
            description:
                'Gather your favorite songs into something that feels like you.',
            action: 'Create a collection',
            onPressed: () => createCollection(context, controller),
          ),
        ...controller.collections.take(3).map((collection) {
          final colTracks = controller.collectionTracks(collection);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ClayTap(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => CollectionDetail(
                    controller: controller,
                    id: collection.id,
                  ),
                ),
              ),
              child: ClaySurface(
                radius: 24,
                depth: 0.8,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CoverArt(
                      path: collection.cover == null
                          ? null
                          : controller.resolve(collection.cover!),
                      size: 56,
                      radius: 17,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            collection.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15.5,
                              color: clay.ink,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${collection.trackIds.length} song${collection.trackIds.length == 1 ? '' : 's'}',
                            style: TextStyle(color: clay.muted, fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                    if (colTracks.isNotEmpty)
                      ClayIconButton(
                        icon: Icons.play_arrow_rounded,
                        tooltip: 'Play ${collection.name}',
                        size: 40,
                        iconSize: 22,
                        accented: true,
                        onPressed: () => controller.play(colTracks),
                      )
                    else
                      Icon(Icons.chevron_right_rounded, color: clay.muted),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        Center(
          child: Text(
            'A little less noise. A little more you.',
            style: TextStyle(color: clay.muted, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _QuickPod extends StatelessWidget {
  const _QuickPod({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    return ClayTap(
      onTap: onTap,
      child: ClaySurface(
        radius: 24,
        depth: 0.78,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                ClaySurface(
                  width: 44,
                  height: 44,
                  radius: 16,
                  color: clay.surfaceRecessed,
                  depth: 0.45,
                  child: Center(
                    child: Icon(icon, color: clay.accent, size: 22),
                  ),
                ),
                if (badge != null)
                  Positioned(
                    right: -6,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5.5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: clay.accent,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        badge!,
                        style: TextStyle(
                          color: clay.onAccent,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                  color: clay.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
