import 'package:flutter/material.dart';
import '../../app/app_controller.dart';
import '../../app/theme/playlist_theme.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../core/widgets/music_widgets.dart';
import '../collections/collection_screen.dart';
import '../library/track.dart';
import 'history_entry.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    required this.controller,
    required this.onNavigate,
  });

  final AppController controller;
  final ValueChanged<int> onNavigate;

  List<({String label, List<HistoryEntry> entries})> _grouped(
    List<HistoryEntry> entries,
  ) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final yesterdayStart = todayStart.subtract(const Duration(days: 1));
    final today = <HistoryEntry>[];
    final yesterday = <HistoryEntry>[];
    final earlier = <HistoryEntry>[];

    for (final e in entries) {
      if (!e.playedAt.isBefore(todayStart)) {
        today.add(e);
      } else if (!e.playedAt.isBefore(yesterdayStart)) {
        yesterday.add(e);
      } else {
        earlier.add(e);
      }
    }

    return [
      if (today.isNotEmpty) (label: 'Today', entries: today),
      if (yesterday.isNotEmpty) (label: 'Yesterday', entries: yesterday),
      if (earlier.isNotEmpty) (label: 'Earlier', entries: earlier),
    ];
  }

  List<Track> _playableRecent() {
    final seen = <String>{};
    final result = <Track>[];
    for (final entry in controller.history) {
      if (seen.add(entry.trackId)) {
        final track = controller.findTrack(entry.trackId);
        if (track != null) result.add(track);
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    final history = controller.history;
    final uniqueTracks = history.map((e) => e.trackId).toSet().length;
    final playable = _playableRecent();
    final sections = _grouped(history);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 176),
      children: [
        PageHeading(
          'Listening history',
          history.isEmpty
              ? 'Every song you play leaves a trace here.'
              : '${history.length} play${history.length == 1 ? '' : 's'} · $uniqueTracks unique song${uniqueTracks == 1 ? '' : 's'}.',
        ),
        if (history.isEmpty)
          EmptyCard(
            icon: Icons.history_rounded,
            title: 'No listening history yet',
            description:
                'Press play on any song in your library or collections, and it will appear right here.',
            action: 'Explore library',
            onPressed: () => onNavigate(1),
          )
        else ...[
          // Stats & action controls
          ClaySurface(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _StatPod(
                        icon: Icons.play_circle_outline_rounded,
                        value: '${history.length}',
                        label: 'Total plays',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatPod(
                        icon: Icons.music_note_rounded,
                        value: '$uniqueTracks',
                        label: 'Unique songs',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ClayButton(
                        icon: Icons.play_arrow_rounded,
                        label: 'Play recent',
                        compact: true,
                        expanded: true,
                        onPressed: playable.isEmpty
                            ? null
                            : () => controller.play(playable),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ClayButton(
                        icon: Icons.delete_sweep_rounded,
                        label: 'Clear history',
                        primary: false,
                        compact: true,
                        expanded: true,
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Clear listening history?'),
                              content: const Text(
                                'Your songs and collections will stay untouched.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Cancel'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Clear'),
                                ),
                              ],
                            ),
                          );
                          if (confirmed == true) {
                            await controller.perform(controller.clearHistory);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          for (final section in sections) ...[
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 10),
              child: Text(
                section.label.toUpperCase(),
                style: TextStyle(
                  fontSize: 11.5,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w800,
                  color: clay.muted,
                ),
              ),
            ),
            for (final entry in section.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _HistoryTile(
                  entry: entry,
                  controller: controller,
                  playablePool: playable,
                ),
              ),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }
}

class _StatPod extends StatelessWidget {
  const _StatPod({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    return ClaySurface(
      recessed: true,
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: clay.accent, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    color: clay.ink,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: clay.muted, fontSize: 11.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.entry,
    required this.controller,
    required this.playablePool,
  });

  final HistoryEntry entry;
  final AppController controller;
  final List<Track> playablePool;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    final track = controller.findTrack(entry.trackId);
    final artPath = entry.artwork == null
        ? null
        : controller.resolve(entry.artwork!);

    return ClayTap(
      onTap: () {
        if (track == null) {
          controller.messages.add('This song is no longer in your library.');
          return;
        }
        controller.play(
          playablePool.isEmpty ? [track] : playablePool,
          selectedId: track.id,
        );
      },
      child: ClaySurface(
        radius: 22,
        depth: 0.72,
        padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
        child: Row(
          children: [
            CoverArt(path: artPath, size: 48, radius: 15),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                      color: track == null ? clay.muted : clay.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${entry.artist} · ${relativeTimeLabel(entry.playedAt)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: clay.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (track != null)
              ClayIconButton(
                icon: Icons.queue_play_next_rounded,
                tooltip: 'Play next',
                size: 36,
                iconSize: 18,
                onPressed: () => controller.playNext(track),
              ),
            PopupMenuButton<String>(
              tooltip: 'History options',
              icon: Icon(Icons.more_vert_rounded, color: clay.muted),
              onSelected: (value) async {
                if (value == 'playNext' && track != null) {
                  await controller.playNext(track);
                } else if (value == 'enqueue' && track != null) {
                  await controller.enqueue(track);
                } else if (value == 'collection' && track != null) {
                  await addTrackToCollection(context, controller, track.id);
                } else if (value == 'remove') {
                  await controller.perform(
                    () => controller.removeHistoryEntry(entry.id),
                  );
                }
              },
              itemBuilder: (_) => [
                if (track != null) ...[
                  const PopupMenuItem(
                    value: 'playNext',
                    child: Text('Play next'),
                  ),
                  const PopupMenuItem(
                    value: 'enqueue',
                    child: Text('Add to queue'),
                  ),
                  const PopupMenuItem(
                    value: 'collection',
                    child: Text('Add to collection'),
                  ),
                ],
                const PopupMenuItem(
                  value: 'remove',
                  child: Text('Remove from history'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
