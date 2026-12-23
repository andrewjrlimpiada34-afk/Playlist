import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import '../features/home/home_screen.dart';
import '../features/library/library_screen.dart';
import '../features/collections/collection_screen.dart';
import '../features/history/history_screen.dart';
import '../features/customize/customize_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/player/player_screen.dart';
import '../services/platform_widgets/platform_bridge.dart';
import '../core/widgets/clay_widgets.dart';
import '../core/widgets/music_widgets.dart';
import 'app_controller.dart';
import 'theme/playlist_theme.dart';
import 'widgets/floating_notch_nav.dart';
import 'widgets/splash_intro.dart';

Future<void> showUserNameDialog(
  BuildContext context,
  AppController controller,
) async {
  final result = await showDialog<String>(
    context: context,
    builder: (_) => _UserNameDialog(initial: controller.preferences.userName),
  );
  if (result != null) {
    await controller.setUserName(result);
    controller.messages.add(
      result.trim().isEmpty
          ? 'Greeting name cleared'
          : 'Welcome, ${result.trim()}!',
    );
  }
}

class _UserNameDialog extends StatefulWidget {
  const _UserNameDialog({required this.initial});
  final String initial;
  @override
  State<_UserNameDialog> createState() => _UserNameDialogState();
}

class _UserNameDialogState extends State<_UserNameDialog> {
  late final _input = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Your name'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Shown in your launch animation and daily greeting.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _input,
          autofocus: true,
          maxLength: 32,
          textCapitalization: TextCapitalization.words,
          onSubmitted: (v) => Navigator.pop(context, v.trim()),
          decoration: const InputDecoration(
            labelText: 'What should we call you?',
            hintText: 'e.g. Alex',
            prefixIcon: Icon(Icons.person_rounded),
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _input.text.trim()),
        child: const Text('Save'),
      ),
    ],
  );
}

class PlaylistApp extends StatefulWidget {
  const PlaylistApp({
    super.key,
    required this.controller,
    this.startupNotice,
    this.showIntro = true,
  });

  final AppController controller;
  final String? startupNotice;
  final bool showIntro;

  @override
  State<PlaylistApp> createState() => _PlaylistAppState();
}

class _PlaylistAppState extends State<PlaylistApp> {
  final messenger = GlobalKey<ScaffoldMessengerState>();
  final navigator = GlobalKey<NavigatorState>();
  final subscriptions = <StreamSubscription<dynamic>>[];

  @override
  void initState() {
    super.initState();
    subscriptions.add(widget.controller.messages.stream.listen(showMessage));
    if (widget.controller.audio != null) {
      subscriptions.add(
        widget.controller.audio!.errors.stream.listen(showMessage),
      );
    }
    PlatformBridge.channel.setMethodCallHandler((call) async {
      if (call.method == 'openPlayer' && navigator.currentContext != null) {
        openPlayer(navigator.currentContext!, widget.controller);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (widget.startupNotice != null) showMessage(widget.startupNotice!);
      try {
        final open = await PlatformBridge.channel.invokeMethod<bool>(
          'initialPlayerLink',
        );
        if (open == true && mounted && navigator.currentContext != null) {
          openPlayer(navigator.currentContext!, widget.controller);
        }
      } catch (_) {
        /* A native launch link is optional. */
      }
    });
  }

  void showMessage(String text) {
    messenger.currentState?.hideCurrentSnackBar();
    messenger.currentState?.showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 4)),
    );
  }

  @override
  void dispose() {
    for (final sub in subscriptions) {
      sub.cancel();
    }
    PlatformBridge.channel.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final prefs = widget.controller.preferences;
      return MaterialApp(
        title: 'Playlist',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: messenger,
        navigatorKey: navigator,
        theme: PlaylistTheme.build(prefs.palette, darkMode: prefs.darkMode),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations:
                MediaQuery.disableAnimationsOf(context) || prefs.reduceMotion,
          ),
          child: child!,
        ),
        home: _AppShell(
          controller: widget.controller,
          showIntro: widget.showIntro,
        ),
      );
    },
  );
}

class _AppShell extends StatefulWidget {
  const _AppShell({required this.controller, required this.showIntro});
  final AppController controller;
  final bool showIntro;
  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int tab = 0;
  late bool _showingIntro = widget.showIntro;

  void navigate(int value) => setState(() => tab = value);

  void replayIntro() => setState(() => _showingIntro = true);

  static const _navItems = [
    FloatingNavItem(
      label: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    FloatingNavItem(
      label: 'Library',
      icon: Icons.library_music_outlined,
      activeIcon: Icons.library_music_rounded,
    ),
    FloatingNavItem(
      label: 'Collections',
      icon: Icons.favorite_border_rounded,
      activeIcon: Icons.favorite_rounded,
    ),
    FloatingNavItem(
      label: 'History',
      icon: Icons.history_rounded,
      activeIcon: Icons.history_toggle_off_rounded,
    ),
    FloatingNavItem(
      label: 'Customize',
      icon: Icons.palette_outlined,
      activeIcon: Icons.palette_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final clay = context.clay;

    final page = IndexedStack(
      index: tab,
      children: [
        HomeScreen(
          controller: c,
          onNavigate: navigate,
          onEditName: () => showUserNameDialog(context, c),
        ),
        LibraryScreen(controller: c),
        CollectionsScreen(controller: c),
        HistoryScreen(controller: c, onNavigate: navigate),
        CustomizeScreen(
          controller: c,
          onEditName: () => showUserNameDialog(context, c),
          onReplayIntro: replayIntro,
        ),
      ],
    );

    return Stack(
      children: [
        Scaffold(
          extendBody: true,
          appBar: AppBar(
            toolbarHeight: 68,
            titleSpacing: 18,
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClaySurface(
                  width: 42,
                  height: 42,
                  radius: 15,
                  color: clay.surfaceElevated,
                  depth: 0.75,
                  child: const Center(child: AppLogoMark(size: 30)),
                ),
                const SizedBox(width: 11),
                Flexible(
                  child: Text(
                    'playlist',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: clay.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 22,
                      letterSpacing: -0.9,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              StreamBuilder<List<MediaItem>>(
                stream: c.audio?.queue,
                initialData: c.audio?.queue.value ?? const [],
                builder: (context, snapshot) {
                  final count = snapshot.data?.length ?? 0;
                  return ClayIconButton(
                    icon: Icons.queue_music_rounded,
                    tooltip: 'Queue',
                    size: 42,
                    iconSize: 20,
                    badgeCount: count > 0 ? count : null,
                    onPressed: () => showQueueSheet(context, c),
                  );
                },
              ),
              const SizedBox(width: 10),
              ClayIconButton(
                icon: Icons.tune_rounded,
                tooltip: 'Settings',
                size: 42,
                iconSize: 20,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => ListenableBuilder(
                      listenable: c,
                      builder: (_, _) => Scaffold(
                        extendBody: true,
                        appBar: AppBar(
                          title: const Text(
                            'Preferences',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        bottomNavigationBar: SafeArea(
                          top: false,
                          child: MiniPlayer(controller: c),
                        ),
                        body: AppBackground(
                          controller: c,
                          child: SettingsScreen(
                            controller: c,
                            onEditName: () => showUserNameDialog(context, c),
                            onReplayIntro: () {
                              Navigator.pop(context);
                              replayIntro();
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
            ],
          ),
          body: AppBackground(
            controller: c,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 850),
                child: page,
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                MiniPlayer(controller: c),
                FloatingNotchNavBar(
                  selectedIndex: tab,
                  onSelected: navigate,
                  items: _navItems,
                ),
              ],
            ),
          ),
        ),
        if (_showingIntro)
          Positioned.fill(
            child: SplashIntroOverlay(
              key: ValueKey('intro_${c.preferences.displayName}'),
              userName: c.preferences.displayName,
              reduceMotion: c.preferences.reduceMotion,
              onFinished: () {
                if (mounted) setState(() => _showingIntro = false);
              },
            ),
          ),
      ],
    );
  }
}
