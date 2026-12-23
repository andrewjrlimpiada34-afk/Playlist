import 'package:flutter/material.dart';
import '../../app/app_controller.dart';
import '../../app/theme/playlist_theme.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../core/widgets/music_widgets.dart';
import '../../core/widgets/playlist_views.dart';
import '../collections/collection_screen.dart';
import 'track.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, required this.controller});
  final AppController controller;
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _searchController = TextEditingController();
  String query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleTrackAction(Track t, String value) async {
    final c = widget.controller;
    if (value == 'playNext') {
      await c.playNext(t);
    } else if (value == 'enqueue') {
      await c.enqueue(t);
    } else if (value == 'collection') {
      await addTrackToCollection(context, c, t.id);
    } else if (value == 'remove' && mounted) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Remove from library?'),
          content: Text(
            '“${t.title}” will also be removed from your collections. The current queue can finish playing it.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Remove'),
            ),
          ],
        ),
      );
      if (confirmed == true) {
        await c.perform(() => c.removeTrack(t.id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final clay = context.clay;
    final filtered = c.tracks
        .where(
          (t) => '${t.title} ${t.artist}'.toLowerCase().contains(
            query.toLowerCase(),
          ),
        )
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 176),
      children: [
        PageHeading(
          'Your library',
          '${c.tracks.length} song${c.tracks.length == 1 ? '' : 's'}, a world of possibilities.',
          trailing: ClayIconButton(
            icon: c.importing ? Icons.hourglass_top_rounded : Icons.add_rounded,
            tooltip: c.importing ? 'Importing…' : 'Import songs',
            size: 46,
            iconSize: 24,
            accented: true,
            onPressed: c.importing ? null : c.importSongs,
          ),
        ),
        ClayInputBox(
          child: TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => query = v),
            decoration: InputDecoration(
              hintText: 'Search songs or artists',
              fillColor: Colors.transparent,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => query = '');
                      },
                    ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Balanced playback actions + View Mode Switcher (List / Vinyl / Grid)
        if (filtered.isNotEmpty) ...[
          Row(
            children: [
              Expanded(
                child: ClayButton(
                  expanded: true,
                  compact: true,
                  icon: Icons.play_arrow_rounded,
                  label: 'Play all',
                  onPressed: () => c.play(filtered, shuffle: false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ClayButton(
                  expanded: true,
                  compact: true,
                  primary: false,
                  icon: Icons.shuffle_rounded,
                  label: 'Shuffle',
                  onPressed: () => c.play(filtered, shuffle: true),
                ),
              ),
              const SizedBox(width: 10),
              ClayIconButton(
                icon: Icons.playlist_add_rounded,
                tooltip: 'Add all to queue',
                size: 42,
                iconSize: 20,
                onPressed: () => c.enqueueAll(filtered, label: 'library'),
              ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        ViewModeSelector(
          mode: c.preferences.viewMode,
          onChanged: c.setViewMode,
        ),
        const SizedBox(height: 20),
        if (c.tracks.isEmpty)
          EmptyCard(
            icon: Icons.library_music_rounded,
            title: 'A home for your favorite sounds',
            description:
                'Import audio files from your device. Your music stays with you, even offline.',
            action: 'Choose audio files',
            onPressed: c.importSongs,
          )
        else if (filtered.isEmpty)
          ClaySurface(
            padding: const EdgeInsets.all(24),
            child: Text(
              'No songs match your search. Try a different title or artist.',
              style: TextStyle(color: clay.muted),
              textAlign: TextAlign.center,
            ),
          )
        else
          TrackCollectionView(
            tracks: filtered,
            controller: c,
            viewMode: c.preferences.viewMode,
            showRemoveFromLibrary: true,
            onPlayTrack: (t) => c.play(filtered, selectedId: t.id),
            onMenuAction: _handleTrackAction,
          ),
      ],
    );
  }
}
