import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:playlist_app/app/app_controller.dart';
import 'package:playlist_app/features/collections/collection.dart';
import 'package:playlist_app/features/customize/preferences.dart';
import 'package:playlist_app/features/library/track.dart';
import 'package:playlist_app/services/storage/library_store.dart';

void main() {
  late Directory directory;
  late LibraryStore store;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('playlist_store_');
    store = LibraryStore(directory);
  });
  tearDown(() async {
    await directory.delete(recursive: true);
  });
  const tracks = [
    Track(id: 'a', title: 'A', sourceId: 'audio/a.wav'),
    Track(id: 'b', title: 'B', sourceId: 'audio/b.wav'),
  ];

  test(
    'Create, edit, reorder, rename and delete collections survive reopening',
    () async {
      final c = AppController(store, const LibraryData(tracks: tracks));
      final collection = MusicCollection(
        id: 'mix',
        name: 'Morning',
        trackIds: ['a', 'b'],
      );
      await c.putCollection(collection);
      await c.putCollection(
        collection
            .reorder(0, 1)
            .copyWith(name: 'Evening', cover: 'images/cover.jpg'),
      );
      var restored = await LibraryStore(directory).read();
      expect(restored.collections.single.name, 'Evening');
      expect(restored.collections.single.trackIds, ['b', 'a']);
      expect(restored.collections.single.cover, 'images/cover.jpg');
      await c.removeTrack('b');
      restored = await LibraryStore(directory).read();
      expect(restored.tracks.map((t) => t.id), ['a']);
      expect(restored.collections.single.trackIds, ['a']);
      await c.deleteCollection('mix');
      expect((await LibraryStore(directory).read()).collections, isEmpty);
    },
  );
  test(
    'Preferences, user name, view mode, clay mode and provider references survive restarts',
    () async {
      await store.write(
        const LibraryData(
          preferences: Preferences(
            background: 'images/bg.png',
            blur: 9,
            palette: 4,
            dimming: .7,
            reduceMotion: true,
            shuffle: true,
            repeat: 2,
            userName: 'Mika',
            viewMode: PlaylistViewMode.vinyl,
            darkMode: true,
          ),
          tracks: [
            Track(
              id: 'remote',
              title: 'Future reference',
              source: TrackSource.appleMusic,
              sourceId: 'catalog-id',
            ),
          ],
        ),
      );
      final saved = await LibraryStore(directory).read();
      expect(saved.preferences.background, 'images/bg.png');
      expect(saved.preferences.blur, 9);
      expect(saved.preferences.palette, 4);
      expect(saved.preferences.reduceMotion, isTrue);
      expect(saved.preferences.shuffle, isTrue);
      expect(saved.preferences.repeat, 2);
      expect(saved.preferences.userName, 'Mika');
      expect(saved.preferences.displayName, 'Mika');
      expect(saved.preferences.viewMode, PlaylistViewMode.vinyl);
      expect(saved.preferences.darkMode, isTrue);
      expect(saved.tracks.single.source, TrackSource.appleMusic);
    },
  );
  test(
    'Listening history records, persists, removes, and clears cleanly',
    () async {
      final c = AppController(store, const LibraryData(tracks: tracks));
      await c.recordPlay(tracks[0], at: DateTime(2026, 12, 24, 9, 30));
      await c.recordPlay(tracks[1], at: DateTime(2026, 12, 24, 9, 45));

      var restored = await LibraryStore(directory).read();
      expect(restored.history, hasLength(2));
      expect(restored.history.first.trackId, 'b');
      expect(restored.history.last.trackId, 'a');

      await c.removeHistoryEntry(c.history.first.id);
      restored = await LibraryStore(directory).read();
      expect(restored.history.map((h) => h.trackId), ['a']);

      await c.clearHistory();
      restored = await LibraryStore(directory).read();
      expect(restored.history, isEmpty);
    },
  );
  test(
    'Legacy version 1 library JSON without history/userName upgrades cleanly',
    () async {
      final legacy = {
        'version': 1,
        'tracks': [tracks[0].toJson()],
        'collections': [],
        'preferences': {
          'background': null,
          'dimming': 0.55,
          'blur': 4,
          'palette': 0,
          'reduceMotion': false,
          'shuffle': false,
          'repeat': 0,
        },
      };
      await File(
        store.resolve('library.json'),
      ).writeAsString(jsonEncode(legacy));
      final restored = await store.read();
      expect(restored.tracks, hasLength(1));
      expect(restored.history, isEmpty);
      expect(restored.preferences.displayName, 'Friend');
      expect(restored.preferences.viewMode, PlaylistViewMode.list);
      expect(restored.preferences.darkMode, isFalse);
    },
  );
  test('Imported copy stays accessible after original is removed', () async {
    final original = File('${directory.path}/picked.wav');
    await original.writeAsBytes([1, 2, 3]);
    final relative = await store.importStream(
      original.openRead(),
      'picked.wav',
      'audio',
    );
    await original.delete();
    expect(
      await File(LibraryStore(directory).resolve(relative)).readAsBytes(),
      [1, 2, 3],
    );
  });
  test('Concurrent saves finish in order with valid JSON', () async {
    await Future.wait(
      List.generate(
        10,
        (i) => store.write(
          LibraryData(
            collections: [MusicCollection(id: 'id', name: 'Mix $i')],
          ),
        ),
      ),
    );
    expect((await store.read()).collections.single.name, 'Mix 9');
  });
  test('Damaged primary recovers backup and keeps damaged file', () async {
    await store.write(
      LibraryData(
        collections: [MusicCollection(id: 'id', name: 'Safe mix')],
      ),
    );
    await store.write(const LibraryData());
    await File(store.resolve('library.json')).writeAsString('{broken');
    final recovering = LibraryStore(directory);
    expect((await recovering.read()).collections.single.name, 'Safe mix');
    expect(recovering.recoveryNotice, isNotNull);
    expect(
      directory.listSync().where((f) => f.path.contains('damaged')),
      hasLength(1),
    );
  });
  test('Unreadable storage does not silently replace the library', () async {
    await File(store.resolve('library.json')).writeAsString('{broken');
    await expectLater(store.read(), throwsFormatException);
    expect(await File(store.resolve('library.json')).readAsString(), '{broken');
  });
}
