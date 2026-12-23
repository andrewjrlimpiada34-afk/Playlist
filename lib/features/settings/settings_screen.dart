import 'dart:io';
import 'package:flutter/material.dart';
import '../../app/app_controller.dart';
import '../../app/theme/playlist_theme.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../core/widgets/music_widgets.dart';
import '../../services/music_providers/music_provider.dart';
import '../library/track.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    required this.onEditName,
    required this.onReplayIntro,
  });

  final AppController controller;
  final VoidCallback onEditName;
  final VoidCallback onReplayIntro;

  @override
  Widget build(BuildContext context) {
    final prefs = controller.preferences;
    final clay = context.clay;
    final providers = <MusicProvider>[
      LocalMusicProvider(controller.resolve),
      const UnconfiguredProvider(TrackSource.spotify, 'Spotify'),
      const UnconfiguredProvider(TrackSource.appleMusic, 'Apple Music'),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      children: [
        const PageHeading(
          'Settings',
          'The little details behind your listening.',
        ),
        // Profile & Launch Animation Card
        ClaySurface(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              ListTile(
                title: Text(
                  'PROFILE & INTRO',
                  style: TextStyle(
                    fontSize: 11.5,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w800,
                    color: clay.muted,
                  ),
                ),
              ),
              ListTile(
                leading: ClaySurface(
                  width: 40,
                  height: 40,
                  radius: 14,
                  color: clay.surfaceRecessed,
                  depth: 0.4,
                  child: Center(
                    child: Icon(Icons.person_rounded, color: clay.accent),
                  ),
                ),
                title: const Text('Display name'),
                subtitle: Text(prefs.displayName),
                trailing: ClayPill(label: 'Edit', onTap: onEditName),
                onTap: onEditName,
              ),
              ListTile(
                leading: ClaySurface(
                  width: 40,
                  height: 40,
                  radius: 14,
                  color: clay.surfaceRecessed,
                  depth: 0.4,
                  child: const Center(child: AppLogoMark(size: 24)),
                ),
                title: const Text('Launch welcome animation'),
                subtitle: const Text('Replay animated logo & greeting'),
                trailing: ClayPill(
                  icon: Icons.play_arrow_rounded,
                  label: 'Play',
                  onTap: onReplayIntro,
                ),
                onTap: onReplayIntro,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Playback Card
        ClaySurface(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              ListTile(
                title: Text(
                  'PLAYBACK',
                  style: TextStyle(
                    fontSize: 11.5,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w800,
                    color: clay.muted,
                  ),
                ),
              ),
              SwitchListTile(
                title: const Text('Shuffle songs'),
                subtitle: const Text('A different order, a new discovery'),
                value: prefs.shuffle,
                onChanged: (v) => controller.perform(
                  () => controller.setPreferences(prefs.copyWith(shuffle: v)),
                ),
              ),
              ListTile(
                title: const Text('Repeat'),
                trailing: DropdownButton<int>(
                  value: prefs.repeat,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('Off')),
                    DropdownMenuItem(value: 1, child: Text('All songs')),
                    DropdownMenuItem(value: 2, child: Text('One song')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      controller.perform(
                        () => controller.setPreferences(
                          prefs.copyWith(repeat: v),
                        ),
                      );
                    }
                  },
                ),
              ),
              ListTile(
                title: const Text('Stop playback'),
                subtitle: const Text('Release the background audio service'),
                trailing: ClayIconButton(
                  tooltip: 'Stop playback',
                  size: 40,
                  iconSize: 20,
                  icon: Icons.stop_rounded,
                  onPressed: controller.audio?.stop,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Music Sources Card
        ClaySurface(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              ListTile(
                title: Text(
                  'MUSIC SOURCES',
                  style: TextStyle(
                    fontSize: 11.5,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w800,
                    color: clay.muted,
                  ),
                ),
              ),
              ...providers.map(
                (provider) => ListTile(
                  leading: Icon(
                    provider.canPlay
                        ? Icons.folder_outlined
                        : Icons.cloud_outlined,
                    color: clay.accent,
                  ),
                  title: Text(provider.name),
                  subtitle: Text(provider.status),
                  trailing: provider.canPlay
                      ? Icon(Icons.check_circle_outline, color: clay.accent)
                      : IconButton(
                          tooltip: '${provider.name} setup information',
                          icon: const Icon(Icons.info_outline_rounded),
                          onPressed: () => showDialog<void>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text('${provider.name} · coming later'),
                              content: Text(
                                provider.source == TrackSource.spotify
                                    ? 'Spotify connection and playback are not implemented. A registered developer app, approved redirect URI, user authorization, and Spotify app integration are needed. Account and access restrictions apply.'
                                    : 'Apple Music connection and playback are not implemented. MusicKit developer setup, user authorization, and an eligible subscription are needed. Apple signing keys must stay on a server.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Got it'),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // About Card with 3D clay logo
        ClaySurface(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClaySurface(
                    width: 48,
                    height: 48,
                    radius: 16,
                    color: clay.surfaceElevated,
                    depth: 0.75,
                    child: const Center(child: AppLogoMark(size: 34)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Made for your own music',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          'Playlist · version 1.0.0',
                          style: TextStyle(color: clay.muted, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'No registration. No backend. Imported songs and images are copied into Playlist storage. Removing the app also removes these copies.',
              ),
              const SizedBox(height: 10),
              const Text(
                'Collections belong to Playlist. They are not synced with music-provider playlists.',
              ),
              const SizedBox(height: 10),
              Text(
                Platform.isAndroid
                    ? 'Add the Playlist widget from your launcher’s widget picker. Choose a song in the app first, then use the widget to play or pause. After a restart, choose a song again.'
                    : 'Android home-screen widgets are available on Android only. iOS widgets are planned.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
