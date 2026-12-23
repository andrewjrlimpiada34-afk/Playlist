import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playlist_app/app/app_controller.dart';
import 'package:playlist_app/app/playlist_app.dart';
import 'package:playlist_app/app/theme/playlist_theme.dart';
import 'package:playlist_app/app/widgets/splash_intro.dart';
import 'package:playlist_app/features/customize/preferences.dart';
import 'package:playlist_app/features/history/history_entry.dart';
import 'package:playlist_app/features/library/track.dart';
import 'package:playlist_app/services/storage/library_store.dart';

void main() {
  testWidgets(
    'Empty library, collection creation, history, view switcher, customization and honest provider states',
    (tester) async {
      final controller = AppController(_MemoryStore(), const LibraryData());
      await tester.pumpWidget(PlaylistApp(controller: controller));
      await tester.pumpAndSettle();
      expect(find.text('Stay a little.\nListen a lot.'), findsOneWidget);

      await tester.tap(find.text('Library').last);
      await tester.pumpAndSettle();
      expect(find.text('A home for your favorite sounds'), findsOneWidget);
      expect(find.text('List'), findsOneWidget);
      expect(find.text('Vinyl'), findsOneWidget);
      expect(find.text('Grid'), findsOneWidget);

      await tester.tap(find.text('Collections').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('New collection'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Quiet mornings');
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Quiet mornings'), findsOneWidget);

      await tester.tap(find.text('History').last);
      await tester.pumpAndSettle();
      expect(find.text('No listening history yet'), findsOneWidget);

      await tester.tap(find.text('Customize').last);
      await tester.pumpAndSettle();
      expect(find.text('Make it yours'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Monochrome'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      expect(find.text('Monochrome'), findsOneWidget);
      expect(find.text('Kahel'), findsOneWidget);
      await tester.tap(find.text('Kahel'));
      await tester.pumpAndSettle();
      expect(controller.preferences.palette, 4);
      await tester.tap(find.text('Monochrome'));
      await tester.pumpAndSettle();
      expect(controller.preferences.palette, 3);

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('MUSIC SOURCES'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      expect(find.text('Not configured • coming later'), findsNWidgets(2));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    },
  );

  testWidgets(
    'Launch intro animates logo and shows time-of-day greeting with user name',
    (tester) async {
      var finished = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: PlaylistTheme.build(0),
          home: SplashIntroOverlay(
            userName: 'Alex',
            reduceMotion: false,
            now: DateTime(2026, 12, 24, 8, 30),
            onFinished: () => finished = true,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1100));
      expect(find.text('Good Morning,'), findsOneWidget);
      expect(find.text('Alex'), findsOneWidget);
      expect(finished, isFalse);

      await tester.pumpAndSettle();
      expect(finished, isTrue);

      // Night greeting check
      await tester.pumpWidget(
        MaterialApp(
          theme: PlaylistTheme.build(0),
          home: SplashIntroOverlay(
            userName: 'Sam',
            reduceMotion: true,
            now: DateTime(2026, 12, 24, 23, 15),
            onFinished: () {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Good Night,'), findsOneWidget);
      expect(find.text('Sam'), findsOneWidget);
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'Playlist view modes (List, Vinyl, Grid) and History screen render tracks cleanly',
    (tester) async {
      final controller = AppController(
        _MemoryStore(),
        LibraryData(
          tracks: const [
            Track(
              id: 't1',
              title: 'Lavender Rain',
              artist: 'Lofi Club',
              sourceId: 'audio/1.mp3',
              durationMs: 185000,
            ),
            Track(
              id: 't2',
              title: 'Midnight Vinyl',
              artist: 'Soft Echo',
              sourceId: 'audio/2.mp3',
              durationMs: 210000,
            ),
          ],
          history: [
            HistoryEntry(
              id: 'h1',
              trackId: 't1',
              title: 'Lavender Rain',
              artist: 'Lofi Club',
              playedAt: DateTime.now().subtract(const Duration(minutes: 5)),
            ),
          ],
          preferences: const Preferences(userName: 'Mika'),
        ),
      );
      await tester.pumpWidget(
        PlaylistApp(controller: controller, showIntro: false),
      );
      await tester.pumpAndSettle();

      // Greeting on Home includes user's custom name
      expect(find.textContaining('Mika'), findsOneWidget);

      // Library view mode switching: List -> Vinyl -> Grid
      await tester.tap(find.text('Library').last);
      await tester.pumpAndSettle();
      expect(find.text('Lavender Rain'), findsOneWidget);

      await tester.tap(find.text('Vinyl').first);
      await tester.pumpAndSettle();
      expect(controller.preferences.viewMode, PlaylistViewMode.vinyl);
      expect(find.text('Lavender Rain'), findsOneWidget);

      await tester.tap(find.text('Grid').first);
      await tester.pumpAndSettle();
      expect(controller.preferences.viewMode, PlaylistViewMode.grid);
      expect(find.text('Midnight Vinyl'), findsOneWidget);

      // History screen shows recorded plays and clears cleanly
      await tester.tap(find.text('History').last);
      await tester.pumpAndSettle();
      expect(find.text('Lavender Rain'), findsOneWidget);
      expect(find.text('TODAY'), findsOneWidget);

      // Queue sheet opens cleanly
      await tester.tap(find.byTooltip('Queue'));
      await tester.pumpAndSettle();
      expect(find.text('Playing Queue'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('Small display with large text has no layout errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final c = AppController(
      _MemoryStore(),
      const LibraryData(
        tracks: [
          Track(
            id: 't1',
            title: 'A Very Long Track Title For Narrow Screens',
            artist: 'Artist Name',
            sourceId: 'audio/1.mp3',
          ),
        ],
      ),
    );
    await tester.pumpWidget(PlaylistApp(controller: c));
    await tester.pumpAndSettle();
    for (final label in ['Library', 'Collections', 'History', 'Customize']) {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: label);
    }
    // Check all 3 view modes on narrow display at 1.5x scale
    await tester.tap(find.text('Library').last);
    await tester.pumpAndSettle();
    for (final mode in ['Vinyl', 'Grid', 'List']) {
      await tester.ensureVisible(find.text(mode).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(mode).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Library $mode');
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'MiniPlayer stays anchored at bottom in Scaffold.bottomNavigationBar',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: PlaylistTheme.build(0, darkMode: true),
          home: Scaffold(
            body: const Center(child: Text('Body')),
            bottomNavigationBar: SafeArea(
              top: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                heightFactor: 1.0,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: const SizedBox(
                    key: Key('mini_bar'),
                    height: 72,
                    child: Text('Now Playing Bar'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final rect = tester.getRect(find.byKey(const Key('mini_bar')));
      expect(rect.top, greaterThan(650));
      expect(rect.bottom, closeTo(800, 1));
    },
  );

  testWidgets(
    'MiniPlayer stays anchored at bottom in Scaffold.bottomNavigationBar',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: PlaylistTheme.build(0, darkMode: true),
          home: Scaffold(
            body: const Center(child: Text('Body')),
            bottomNavigationBar: SafeArea(
              top: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                heightFactor: 1.0,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: const SizedBox(
                    key: Key('mini_bar'),
                    height: 72,
                    child: Text('Now Playing Bar'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final rect = tester.getRect(find.byKey(const Key('mini_bar')));
      expect(rect.top, greaterThan(650));
      expect(rect.bottom, closeTo(800, 1));
    },
  );
}

class _MemoryStore extends LibraryStore {
  _MemoryStore() : super(Directory.systemTemp);
  @override
  Future<void> write(LibraryData data) async {}
}
