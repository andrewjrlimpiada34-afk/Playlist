import 'package:flutter/material.dart';
import '../../app/app_controller.dart';
import '../../app/theme/playlist_theme.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../core/widgets/music_widgets.dart';
import '../../core/widgets/playlist_views.dart';
import '../customize/preferences.dart';
import '../player/player_screen.dart';
import 'collection.dart';

Future<String?> collectionName(BuildContext context, {String initial = ''}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(initial: initial),
    );

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});
  final String initial;
  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final input = TextEditingController(text: widget.initial);
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.initial.isEmpty ? 'New collection' : 'Rename collection',
    ),
    content: TextField(
      controller: input,
      autofocus: true,
      maxLength: 60,
      onChanged: (_) => setState(() {}),
      onSubmitted: (v) {
        if (v.trim().isNotEmpty) Navigator.pop(context, v.trim());
      },
      decoration: const InputDecoration(
        labelText: 'Give it a name',
        hintText: 'Late-night daydreams',
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: input.text.trim().isEmpty
            ? null
            : () => Navigator.pop(context, input.text.trim()),
        child: const Text('Save'),
      ),
    ],
  );
}

Future<void> createCollection(BuildContext context, AppController c) async {
  final name = await collectionName(context);
  if (name != null) {
    await c.perform(
      () => c.putCollection(
        MusicCollection(
          id: '${DateTime.now().microsecondsSinceEpoch}',
          name: name,
        ),
      ),
    );
  }
}

Future<void> addTrackToCollection(
  BuildContext context,
  AppController c,
  String id,
) async {
  if (c.collections.isEmpty) {
    await createCollection(context, c);
    if (!context.mounted || c.collections.isEmpty) return;
  }
  if (!context.mounted) return;
  final chosen = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          const ListTile(
            title: Text(
              'Add to collection',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          ...c.collections.map(
            (collection) => ListTile(
              leading: CoverArt(
                path: collection.cover == null
                    ? null
                    : c.resolve(collection.cover!),
                size: 44,
                radius: 13,
              ),
              title: Text(collection.name),
              subtitle: Text(
                collection.trackIds.contains(id)
                    ? 'Already added'
                    : '${collection.trackIds.length} songs',
              ),
              enabled: !collection.trackIds.contains(id),
              onTap: () => Navigator.pop(context, collection.id),
            ),
          ),
        ],
      ),
    ),
  );
  if (chosen != null) {
    final collection = c.collections.firstWhere((c) => c.id == chosen);
    await c.perform(() async {
      await c.putCollection(
        collection.copyWith(trackIds: [...collection.trackIds, id]),
      );
      c.messages.add('Added to ${collection.name}');
    });
  }
}

class CollectionsScreen extends StatelessWidget {
  const CollectionsScreen({super.key, required this.controller});
  final AppController controller;

  void _openDetail(BuildContext context, String id) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CollectionDetail(controller: controller, id: id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mode = controller.preferences.viewMode;
    final collections = controller.collections;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 176),
      children: [
        const PageHeading(
          'Collections',
          'A soundtrack for every version of you.',
        ),
        Row(
          children: [
            Expanded(
              child: ClayButton(
                expanded: true,
                compact: true,
                onPressed: () => createCollection(context, controller),
                icon: Icons.add_rounded,
                label: 'New collection',
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ViewModeSelector(mode: mode, onChanged: controller.setViewMode),
        const SizedBox(height: 20),
        if (collections.isEmpty)
          EmptyCard(
            icon: Icons.favorite_border_rounded,
            title: 'Collect a feeling',
            description:
                'Keep your morning energy, quiet evenings, and everything in between in their own little collections.',
            action: 'Make your first collection',
            onPressed: () => createCollection(context, controller),
          )
        else
          switch (mode) {
            PlaylistViewMode.list => Column(
              children: [
                for (final col in collections)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _CollectionListCard(
                      collection: col,
                      controller: controller,
                      onTap: () => _openDetail(context, col.id),
                    ),
                  ),
              ],
            ),
            PlaylistViewMode.vinyl => Column(
              children: [
                for (final col in collections)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _CollectionVinylCard(
                      collection: col,
                      controller: controller,
                      onTap: () => _openDetail(context, col.id),
                    ),
                  ),
              ],
            ),
            PlaylistViewMode.grid => _CollectionGrid(
              collections: collections,
              controller: controller,
              onOpen: (id) => _openDetail(context, id),
            ),
          },
      ],
    );
  }
}

class _CollectionListCard extends StatelessWidget {
  const _CollectionListCard({
    required this.collection,
    required this.controller,
    required this.onTap,
  });
  final MusicCollection collection;
  final AppController controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    final tracks = controller.collectionTracks(collection);
    return ClayTap(
      onTap: onTap,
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
              size: 58,
              radius: 18,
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
                      fontSize: 16,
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
            if (tracks.isNotEmpty) ...[
              ClayIconButton(
                icon: Icons.play_arrow_rounded,
                tooltip: 'Play ${collection.name}',
                size: 40,
                iconSize: 22,
                accented: true,
                onPressed: () => controller.play(tracks),
              ),
              const SizedBox(width: 6),
            ],
            Icon(Icons.chevron_right_rounded, color: clay.muted),
          ],
        ),
      ),
    );
  }
}

class _CollectionVinylCard extends StatelessWidget {
  const _CollectionVinylCard({
    required this.collection,
    required this.controller,
    required this.onTap,
  });
  final MusicCollection collection;
  final AppController controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    final tracks = controller.collectionTracks(collection);
    final coverPath = collection.cover == null
        ? null
        : controller.resolve(collection.cover!);
    return ClayTap(
      onTap: onTap,
      child: ClaySurface(
        radius: 28,
        depth: 0.9,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 120,
              height: 88,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Positioned(
                    left: 32,
                    child: Container(
                      width: 78,
                      height: 78,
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
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: clay.accentSoft,
                          ),
                        ),
                      ),
                    ),
                  ),
                  CoverArt(path: coverPath, size: 84, radius: 20),
                ],
              ),
            ),
            const SizedBox(width: 12),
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
                      fontSize: 16.5,
                      color: clay.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${collection.trackIds.length} song${collection.trackIds.length == 1 ? '' : 's'}',
                    style: TextStyle(color: clay.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ClayIconButton(
                        icon: Icons.play_arrow_rounded,
                        tooltip: 'Play collection',
                        size: 38,
                        iconSize: 21,
                        accented: true,
                        onPressed: tracks.isEmpty
                            ? null
                            : () => controller.play(tracks),
                      ),
                      const SizedBox(width: 8),
                      ClayIconButton(
                        icon: Icons.playlist_add_rounded,
                        tooltip: 'Add collection to queue',
                        size: 38,
                        iconSize: 19,
                        onPressed: tracks.isEmpty
                            ? null
                            : () => controller.enqueueAll(
                                tracks,
                                label: collection.name,
                              ),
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

class _CollectionGrid extends StatelessWidget {
  const _CollectionGrid({
    required this.collections,
    required this.controller,
    required this.onOpen,
  });

  final List<MusicCollection> collections;
  final AppController controller;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    final scale = (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(
      1.0,
      2.2,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 560 ? 3 : 2;
        final tileWidth = (constraints.maxWidth - (columns - 1) * 14) / columns;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: collections.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            mainAxisExtent: tileWidth + 78 * scale,
          ),
          itemBuilder: (context, i) {
            final col = collections[i];
            final tracks = controller.collectionTracks(col);
            return ClayTap(
              onTap: () => onOpen(col.id),
              child: ClaySurface(
                radius: 26,
                depth: 0.85,
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (_, box) => Stack(
                          fit: StackFit.expand,
                          children: [
                            CoverArt(
                              path: col.cover == null
                                  ? null
                                  : controller.resolve(col.cover!),
                              size: box.maxWidth,
                              radius: 18,
                            ),
                            if (tracks.isNotEmpty)
                              Positioned(
                                bottom: 8,
                                right: 8,
                                child: ClayIconButton(
                                  icon: Icons.play_arrow_rounded,
                                  tooltip: 'Play ${col.name}',
                                  size: 38,
                                  iconSize: 21,
                                  accented: true,
                                  onPressed: () => controller.play(tracks),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      col.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                        color: clay.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${col.trackIds.length} song${col.trackIds.length == 1 ? '' : 's'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: clay.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class CollectionDetail extends StatelessWidget {
  const CollectionDetail({
    super.key,
    required this.controller,
    required this.id,
  });
  final AppController controller;
  final String id;

  Future<void> chooseTracks(
    BuildContext context,
    MusicCollection collection,
  ) async {
    final ids = [...collection.trackIds];
    final result = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * .7,
            child: Column(
              children: [
                ListTile(
                  title: const Text(
                    'Choose your songs',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  trailing: TextButton(
                    onPressed: () => Navigator.pop(context, ids),
                    child: const Text('Done'),
                  ),
                ),
                if (controller.tracks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Import songs in your library first.'),
                  ),
                Expanded(
                  child: ListView(
                    children: controller.tracks
                        .map(
                          (track) => CheckboxListTile(
                            value: ids.contains(track.id),
                            title: Text(track.title),
                            subtitle: Text(track.artist),
                            onChanged: (checked) => update(() {
                              if (checked == true) {
                                ids.add(track.id);
                              } else {
                                ids.remove(track.id);
                              }
                            }),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (result != null) {
      await controller.perform(
        () => controller.putCollection(collection.copyWith(trackIds: result)),
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final clay = context.clay;
      final matches = controller.collections.where((c) => c.id == id);
      if (matches.isEmpty) {
        return const Scaffold(body: Center(child: Text('Collection removed')));
      }
      final collection = matches.first;
      final tracks = controller.collectionTracks(collection);
      final mode = controller.preferences.viewMode;

      return Scaffold(
        extendBody: true,
        appBar: AppBar(
          title: Text(
            collection.name,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            PopupMenuButton<String>(
              onSelected: (action) async {
                if (action == 'rename') {
                  final name = await collectionName(
                    context,
                    initial: collection.name,
                  );
                  if (name != null) {
                    await controller.perform(
                      () => controller.putCollection(
                        collection.copyWith(name: name),
                      ),
                    );
                  }
                } else if (action == 'cover') {
                  await controller.perform(() async {
                    final cover = await controller.pickImage();
                    if (cover != null) {
                      await controller.putCollection(
                        collection.copyWith(cover: cover),
                      );
                    }
                  });
                } else if (action == 'clearCover') {
                  await controller.perform(
                    () => controller.putCollection(
                      collection.copyWith(removeCover: true),
                    ),
                  );
                } else if (action == 'delete') {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete collection?'),
                      content: const Text(
                        'Your songs will stay in the library.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true) {
                    await controller.perform(() async {
                      await controller.deleteCollection(id);
                      if (context.mounted) Navigator.pop(context);
                    });
                  }
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'rename', child: Text('Rename')),
                const PopupMenuItem(
                  value: 'cover',
                  child: Text('Choose cover'),
                ),
                if (collection.cover != null)
                  const PopupMenuItem(
                    value: 'clearCover',
                    child: Text('Remove cover'),
                  ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete collection'),
                ),
              ],
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: MiniPlayer(controller: controller),
        ),
        body: AppBackground(
          controller: controller,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
            children: [
              // Sculpted Clay Hero Header
              ClaySurface(
                radius: 30,
                depth: 1.0,
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    CoverArt(
                      size: 152,
                      radius: 26,
                      path: collection.cover == null
                          ? null
                          : controller.resolve(collection.cover!),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      collection.name,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${tracks.length} song${tracks.length == 1 ? '' : 's'}',
                      style: TextStyle(color: clay.muted),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: ClayButton(
                            expanded: true,
                            compact: true,
                            icon: Icons.play_arrow_rounded,
                            label: 'Play',
                            onPressed: tracks.isEmpty
                                ? null
                                : () => controller.play(tracks, shuffle: false),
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
                            onPressed: tracks.isEmpty
                                ? null
                                : () => controller.play(tracks, shuffle: true),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ClayButton(
                            expanded: true,
                            compact: true,
                            primary: false,
                            icon: Icons.playlist_add_rounded,
                            label: 'Add to queue',
                            onPressed: tracks.isEmpty
                                ? null
                                : () => controller.enqueueAll(
                                    tracks,
                                    label: collection.name,
                                  ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ClayButton(
                            expanded: true,
                            compact: true,
                            primary: false,
                            icon: Icons.edit_rounded,
                            label: 'Edit songs',
                            onPressed: () => chooseTracks(context, collection),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ViewModeSelector(mode: mode, onChanged: controller.setViewMode),
              const SizedBox(height: 18),
              if (tracks.isEmpty)
                ClaySurface(
                  padding: const EdgeInsets.all(28),
                  child: Text(
                    'A blank canvas. Tap “Edit songs” to make it yours.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: clay.muted),
                  ),
                ),
              if (tracks.isNotEmpty) ...[
                if (mode == PlaylistViewMode.list)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 10),
                    child: Text(
                      'Hold and drag a song to change its order.',
                      style: TextStyle(color: clay.muted, fontSize: 12.5),
                    ),
                  ),
                TrackCollectionView(
                  tracks: tracks,
                  controller: controller,
                  viewMode: mode,
                  reorderable: mode == PlaylistViewMode.list,
                  onReorder: (from, to) => controller.perform(
                    () =>
                        controller.putCollection(collection.reorder(from, to)),
                  ),
                  onPlayTrack: (t) => controller.play(tracks, selectedId: t.id),
                  onMenuAction: (t, action) async {
                    if (action == 'playNext') {
                      await controller.playNext(t);
                    } else if (action == 'enqueue') {
                      await controller.enqueue(t);
                    } else if (action == 'collection') {
                      await addTrackToCollection(context, controller, t.id);
                    }
                  },
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
