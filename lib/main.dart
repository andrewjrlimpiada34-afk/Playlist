import 'dart:io';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'app/app_controller.dart';
import 'app/playlist_app.dart';
import 'services/audio/playlist_audio_handler.dart';
import 'services/storage/library_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final root = await getApplicationDocumentsDirectory();
    final store = LibraryStore(Directory(p.join(root.path, 'playlist')));
    final data = await store.read();
    PlaylistAudioHandler? handler;
    String? notice = store.recoveryNotice;
    try {
      handler = await AudioService.init(
        builder: () => PlaylistAudioHandler(store.resolve),
        config: const AudioServiceConfig(
          androidNotificationChannelId: 'com.playlistapp.playback',
          androidNotificationChannelName: 'Playlist playback',
          androidNotificationOngoing: false,
          androidStopForegroundOnPause: false,
        ),
      );
      await handler.initialize();
      await handler.setShuffleMode(
        data.preferences.shuffle
            ? AudioServiceShuffleMode.all
            : AudioServiceShuffleMode.none,
      );
      await handler.setRepeatMode(
        [
          AudioServiceRepeatMode.none,
          AudioServiceRepeatMode.all,
          AudioServiceRepeatMode.one,
        ][data.preferences.repeat],
      );
    } catch (_) {
      notice =
          'Audio could not start. Your library is available; restart the app to retry playback.';
    }
    runApp(
      PlaylistApp(
        controller: AppController(store, data, audio: handler),
        startupNotice: notice,
      ),
    );
  } catch (_) {
    runApp(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.library_music_rounded, size: 64),
                    const SizedBox(height: 24),
                    const Text(
                      'Your library could not be opened.',
                      style: TextStyle(fontSize: 24),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Your saved files have been kept. Check available storage, then restart Playlist.',
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: main,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
