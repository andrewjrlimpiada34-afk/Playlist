import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import '../../app/app_controller.dart';
import '../../app/theme/playlist_theme.dart';
import '../../features/customize/preferences.dart';
import '../../features/library/track.dart';
import 'clay_widgets.dart';
import 'music_widgets.dart';

/// Renders a list of tracks in the user's chosen view mode: List, Vinyl, or Grid.
class TrackCollectionView extends StatelessWidget {
  const TrackCollectionView({
    super.key,
    required this.tracks,
    required this.controller,
    required this.viewMode,
    required this.onPlayTrack,
    this.onMenuAction,
    this.showRemoveFromLibrary = false,
    this.reorderable = false,
    this.onReorder,
  });

  final List<Track> tracks;
  final AppController controller;
  final PlaylistViewMode viewMode;
  final ValueChanged<Track> onPlayTrack;
  final Future<void> Function(Track track, String action)? onMenuAction;
  final bool showRemoveFromLibrary;
  final bool reorderable;
  final void Function(int from, int to)? onReorder;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<MediaItem?>(
      stream: controller.audio?.mediaItem,
      initialData: controller.audio?.mediaItem.value,
      builder: (context, itemSnap) => StreamBuilder<PlaybackState>(
        stream: controller.audio?.playbackState,
        initialData: controller.audio?.playbackState.value,
        builder: (context, stateSnap) {
          final currentId = itemSnap.data?.id;
          final isPlaying = stateSnap.data?.playing ?? false;

          return switch (viewMode) {
            PlaylistViewMode.list => _buildList(context, currentId, isPlaying),
            PlaylistViewMode.vinyl => _buildVinyl(
              context,
              currentId,
              isPlaying,
            ),
            PlaylistViewMode.grid => _buildGrid(context, currentId, isPlaying),
          };
        },
      ),
    );
  }

  Widget _buildList(BuildContext context, String? currentId, bool isPlaying) {
    if (reorderable && onReorder != null) {
      return ClaySurface(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: tracks.length,
          onReorderItem: (oldIndex, newIndex) => onReorder!(oldIndex, newIndex),
          itemBuilder: (context, i) {
            final t = tracks[i];
            return Padding(
              key: ValueKey(t.id),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: TrackTile(
                track: t,
                controller: controller,
                isCurrent: t.id == currentId,
                isPlaying: t.id == currentId && isPlaying,
                onTap: () => onPlayTrack(t),
                onMenu: onMenuAction == null
                    ? null
                    : (action) => onMenuAction!(t, action),
                showRemoveFromLibrary: showRemoveFromLibrary,
                showDragHandle: true,
                embedded: true,
              ),
            );
          },
        ),
      );
    }

    return Column(
      children: [
        for (final t in tracks)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TrackTile(
              track: t,
              controller: controller,
              isCurrent: t.id == currentId,
              isPlaying: t.id == currentId && isPlaying,
              onTap: () => onPlayTrack(t),
              onMenu: onMenuAction == null
                  ? null
                  : (action) => onMenuAction!(t, action),
              showRemoveFromLibrary: showRemoveFromLibrary,
            ),
          ),
      ],
    );
  }

  Widget _buildVinyl(BuildContext context, String? currentId, bool isPlaying) {
    return Column(
      children: [
        for (final t in tracks)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _VinylTrackCard(
              track: t,
              controller: controller,
              isCurrent: t.id == currentId,
              isPlaying: t.id == currentId && isPlaying,
              onPlay: () => onPlayTrack(t),
              onMenu: onMenuAction == null
                  ? null
                  : (action) => onMenuAction!(t, action),
              showRemoveFromLibrary: showRemoveFromLibrary,
            ),
          ),
      ],
    );
  }

  Widget _buildGrid(BuildContext context, String? currentId, bool isPlaying) {
    final scale = (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(
      1.0,
      2.2,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 560 ? 3 : 2;
        final tileWidth = (constraints.maxWidth - (columns - 1) * 14) / columns;
        final textArea = 84 * scale;
        final mainAxisExtent = tileWidth + textArea;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: tracks.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            mainAxisExtent: mainAxisExtent,
          ),
          itemBuilder: (context, i) {
            final t = tracks[i];
            return _GridTrackCard(
              track: t,
              controller: controller,
              isCurrent: t.id == currentId,
              isPlaying: t.id == currentId && isPlaying,
              onPlay: () => onPlayTrack(t),
              onMenu: onMenuAction == null
                  ? null
                  : (action) => onMenuAction!(t, action),
              showRemoveFromLibrary: showRemoveFromLibrary,
            );
          },
        );
      },
    );
  }
}

class TrackTile extends StatelessWidget {
  const TrackTile({
    super.key,
    required this.track,
    required this.controller,
    required this.onTap,
    this.onMenu,
    this.isCurrent = false,
    this.isPlaying = false,
    this.showRemoveFromLibrary = false,
    this.showDragHandle = false,
    this.embedded = false,
  });

  final Track track;
  final AppController controller;
  final VoidCallback onTap;
  final ValueChanged<String>? onMenu;
  final bool isCurrent;
  final bool isPlaying;
  final bool showRemoveFromLibrary;
  final bool showDragHandle;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    final artPath = track.artwork == null
        ? null
        : controller.resolve(track.artwork!);
    final durationText = track.durationMs == null
        ? null
        : timeLabel(Duration(milliseconds: track.durationMs!));

    final content = Row(
      children: [
        if (showDragHandle) ...[
          Icon(Icons.drag_indicator_rounded, size: 20, color: clay.muted),
          const SizedBox(width: 6),
        ],
        Stack(
          alignment: Alignment.center,
          children: [
            CoverArt(path: artPath, size: 52, radius: 16),
            if (isCurrent)
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: clay.accent.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  isPlaying
                      ? Icons.graphic_eq_rounded
                      : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
          ],
        ),
        const SizedBox(width: 14),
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
                  fontSize: 15,
                  color: isCurrent ? clay.accent : clay.ink,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      track.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: clay.muted, fontSize: 12.5),
                    ),
                  ),
                  if (durationText != null) ...[
                    Text(
                      ' · $durationText',
                      style: TextStyle(
                        color: clay.muted.withValues(alpha: 0.8),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        ClayIconButton(
          icon: Icons.playlist_add_rounded,
          tooltip: 'Add to queue',
          size: 36,
          iconSize: 18,
          onPressed: () => controller.enqueue(track),
        ),
        if (onMenu != null)
          _TrackOptionsMenu(
            onSelected: onMenu!,
            showRemoveFromLibrary: showRemoveFromLibrary,
          ),
      ],
    );

    if (embedded) {
      return ClayTap(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isCurrent ? clay.accentSoft.withValues(alpha: 0.22) : null,
            borderRadius: BorderRadius.circular(18),
          ),
          child: content,
        ),
      );
    }

    return ClayTap(
      onTap: onTap,
      child: ClaySurface(
        radius: 22,
        depth: isCurrent ? 1.05 : 0.72,
        color: isCurrent
            ? Color.lerp(clay.surface, clay.accentSoft, 0.22)
            : clay.surface,
        padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
        child: content,
      ),
    );
  }
}

class _VinylTrackCard extends StatelessWidget {
  const _VinylTrackCard({
    required this.track,
    required this.controller,
    required this.isCurrent,
    required this.isPlaying,
    required this.onPlay,
    this.onMenu,
    required this.showRemoveFromLibrary,
  });

  final Track track;
  final AppController controller;
  final bool isCurrent;
  final bool isPlaying;
  final VoidCallback onPlay;
  final ValueChanged<String>? onMenu;
  final bool showRemoveFromLibrary;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    final artPath = track.artwork == null
        ? null
        : controller.resolve(track.artwork!);
    final durationText = track.durationMs == null
        ? null
        : timeLabel(Duration(milliseconds: track.durationMs!));

    return ClayTap(
      onTap: onPlay,
      child: ClaySurface(
        radius: 28,
        depth: isCurrent ? 1.1 : 0.85,
        color: isCurrent
            ? Color.lerp(clay.surface, clay.accentSoft, 0.2)
            : clay.surface,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            // Tactile Vinyl Sleeve + Peeking Disc
            SizedBox(
              width: 106,
              height: 80,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.centerLeft,
                children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    left: isCurrent ? 32 : 24,
                    child: _MiniSpinningDisc(
                      size: 70,
                      artwork: artPath,
                      playing: isPlaying,
                      reduceMotion: controller.preferences.reduceMotion,
                    ),
                  ),
                  CoverArt(path: artPath, size: 74, radius: 17),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isCurrent)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: ClayPill(
                        selected: true,
                        icon: isPlaying
                            ? Icons.graphic_eq_rounded
                            : Icons.pause_rounded,
                        label: isPlaying ? 'Spinning' : 'Paused',
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                      ),
                    ),
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15.5,
                      color: isCurrent ? clay.accent : clay.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    durationText == null
                        ? track.artist
                        : '${track.artist} · $durationText',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: clay.muted, fontSize: 12.5),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      ClayIconButton(
                        icon: isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        tooltip: isPlaying ? 'Pause' : 'Play',
                        size: 34,
                        iconSize: 19,
                        accented: true,
                        onPressed: isPlaying ? controller.audio?.pause : onPlay,
                      ),
                      const SizedBox(width: 6),
                      ClayIconButton(
                        icon: Icons.queue_play_next_rounded,
                        tooltip: 'Play next',
                        size: 34,
                        iconSize: 17,
                        onPressed: () => controller.playNext(track),
                      ),
                      const Spacer(),
                      if (onMenu != null)
                        _TrackOptionsMenu(
                          onSelected: onMenu!,
                          showRemoveFromLibrary: showRemoveFromLibrary,
                          compact: true,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniSpinningDisc extends StatefulWidget {
  const _MiniSpinningDisc({
    required this.size,
    required this.artwork,
    required this.playing,
    required this.reduceMotion,
  });

  final double size;
  final String? artwork;
  final bool playing;
  final bool reduceMotion;

  @override
  State<_MiniSpinningDisc> createState() => _MiniSpinningDiscState();
}

class _MiniSpinningDiscState extends State<_MiniSpinningDisc>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rot = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_MiniSpinningDisc oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.playing &&
        !widget.reduceMotion &&
        !MediaQuery.disableAnimationsOf(context)) {
      if (!_rot.isAnimating) _rot.repeat();
    } else {
      _rot.stop();
    }
  }

  @override
  void dispose() {
    _rot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    return RotationTransition(
      turns: _rot,
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const SweepGradient(
            colors: [
              Color(0xFF1F1C2A),
              Color(0xFF39324D),
              Color(0xFF181520),
              Color(0xFF312A42),
              Color(0xFF1F1C2A),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(3, 4),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            for (final factor in [.86, .72, .58])
              Container(
                width: widget.size * factor,
                height: widget.size * factor,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                    width: 1,
                  ),
                ),
              ),
            Container(
              width: widget.size * 0.34,
              height: widget.size * 0.34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: clay.accentSoft,
              ),
            ),
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: clay.surface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridTrackCard extends StatelessWidget {
  const _GridTrackCard({
    required this.track,
    required this.controller,
    required this.isCurrent,
    required this.isPlaying,
    required this.onPlay,
    this.onMenu,
    required this.showRemoveFromLibrary,
  });

  final Track track;
  final AppController controller;
  final bool isCurrent;
  final bool isPlaying;
  final VoidCallback onPlay;
  final ValueChanged<String>? onMenu;
  final bool showRemoveFromLibrary;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    final artPath = track.artwork == null
        ? null
        : controller.resolve(track.artwork!);

    return ClayTap(
      onTap: onPlay,
      child: ClaySurface(
        radius: 26,
        depth: isCurrent ? 1.05 : 0.8,
        color: isCurrent
            ? Color.lerp(clay.surface, clay.accentSoft, 0.2)
            : clay.surface,
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (_, box) => Stack(
                  fit: StackFit.expand,
                  children: [
                    CoverArt(path: artPath, size: box.maxWidth, radius: 18),
                    if (onMenu != null)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          decoration: BoxDecoration(
                            color: clay.surface.withValues(alpha: 0.88),
                            shape: BoxShape.circle,
                          ),
                          child: _TrackOptionsMenu(
                            onSelected: onMenu!,
                            showRemoveFromLibrary: showRemoveFromLibrary,
                            compact: true,
                          ),
                        ),
                      ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: ClayIconButton(
                        icon: isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        tooltip: isPlaying ? 'Pause' : 'Play',
                        size: 38,
                        iconSize: 21,
                        accented: true,
                        onPressed: isPlaying ? controller.audio?.pause : onPlay,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: isCurrent ? clay.accent : clay.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              track.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: clay.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackOptionsMenu extends StatelessWidget {
  const _TrackOptionsMenu({
    required this.onSelected,
    required this.showRemoveFromLibrary,
    this.compact = false,
  });

  final ValueChanged<String> onSelected;
  final bool showRemoveFromLibrary;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    return PopupMenuButton<String>(
      tooltip: 'Song options',
      padding: EdgeInsets.zero,
      iconSize: compact ? 18 : 22,
      constraints: compact
          ? const BoxConstraints.tightFor(width: 32, height: 32)
          : null,
      icon: Icon(Icons.more_vert_rounded, color: clay.muted),
      onSelected: onSelected,
      itemBuilder: (_) => [
        const PopupMenuItem(
          value: 'playNext',
          child: Row(
            children: [
              Icon(Icons.queue_play_next_rounded, size: 18),
              SizedBox(width: 10),
              Text('Play next'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'enqueue',
          child: Row(
            children: [
              Icon(Icons.playlist_add_rounded, size: 18),
              SizedBox(width: 10),
              Text('Add to queue'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'collection',
          child: Row(
            children: [
              Icon(Icons.favorite_border_rounded, size: 18),
              SizedBox(width: 10),
              Text('Add to collection'),
            ],
          ),
        ),
        if (showRemoveFromLibrary)
          PopupMenuItem(
            value: 'remove',
            child: Row(
              children: [
                Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: clay.danger,
                ),
                const SizedBox(width: 10),
                Text(
                  'Remove from library',
                  style: TextStyle(color: clay.danger),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
