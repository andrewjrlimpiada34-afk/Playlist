import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../app/app_controller.dart';
import '../../app/theme/playlist_theme.dart';
import '../../features/customize/preferences.dart';
import 'clay_widgets.dart';

class AppLogoMark extends StatelessWidget {
  const AppLogoMark({super.key, this.size = 36});
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/icons/app_logo.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    filterQuality: FilterQuality.high,
    errorBuilder: (_, _, _) => Icon(
      Icons.music_note_rounded,
      size: size * 0.8,
      color: context.clay.accent,
    ),
  );
}

class AppBackground extends StatelessWidget {
  const AppBackground({
    super.key,
    required this.controller,
    required this.child,
  });
  final AppController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final prefs = controller.preferences;
    final clay = context.clay;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [clay.canvas, clay.canvasAlt, clay.canvas],
            ),
          ),
        ),
        if (prefs.background != null) ...[
          ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: prefs.blur,
              sigmaY: prefs.blur,
            ),
            child: Image.file(
              File(controller.resolve(prefs.background!)),
              cacheWidth:
                  (MediaQuery.sizeOf(context).width *
                          MediaQuery.devicePixelRatioOf(context))
                      .round()
                      .clamp(1, 1600),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          if (clay.isDark) ...[
            ColoredBox(color: Colors.black.withValues(alpha: prefs.dimming)),
            // Minimum dark scrim keeps light foreground text legible.
            const ColoredBox(color: Color(0x99000000)),
          ] else ...[
            ColoredBox(
              color: clay.canvas.withValues(
                alpha: prefs.dimming.clamp(0.45, 0.9),
              ),
            ),
            // Minimum soft veil preserves dark ink contrast over busy photos.
            ColoredBox(color: clay.canvas.withValues(alpha: 0.42)),
          ],
        ],
        child,
      ],
    );
  }
}

class CoverArt extends StatelessWidget {
  const CoverArt({
    super.key,
    this.path,
    this.size = 56,
    this.round = false,
    this.radius,
  });
  final String? path;
  final double size;
  final bool round;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    final r = round ? size : (radius ?? 16.0);
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [clay.accentSoft, clay.accent],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.music_note_rounded,
          color: clay.onAccent,
          size: size * 0.46,
        ),
      ),
    );
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(r),
        boxShadow: [
          BoxShadow(
            color: clay.shadowDark.withValues(alpha: clay.isDark ? 0.55 : 0.65),
            offset: const Offset(3, 5),
            blurRadius: 10,
            spreadRadius: -2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(r),
        child: path == null
            ? fallback
            : Image.file(
                File(path!),
                width: size,
                height: size,
                fit: BoxFit.cover,
                cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                    .round()
                    .clamp(64, 1024),
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}

class Vinyl extends StatefulWidget {
  const Vinyl({
    super.key,
    this.artwork,
    required this.playing,
    required this.reduceMotion,
    this.size = 260,
  });
  final String? artwork;
  final bool playing, reduceMotion;
  final double size;
  @override
  State<Vinyl> createState() => _VinylState();
}

class _VinylState extends State<Vinyl> with SingleTickerProviderStateMixin {
  late final AnimationController rotation = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    sync();
  }

  @override
  void didUpdateWidget(Vinyl oldWidget) {
    super.didUpdateWidget(oldWidget);
    sync();
  }

  void sync() {
    if (widget.playing &&
        !widget.reduceMotion &&
        !MediaQuery.disableAnimationsOf(context)) {
      if (!rotation.isAnimating) rotation.repeat();
    } else {
      rotation.stop();
    }
  }

  @override
  void dispose() {
    rotation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    return Semantics(
      label: 'Vinyl record',
      image: true,
      child: Container(
        width: widget.size + 18,
        height: widget.size + 18,
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: clay.surface,
          boxShadow: [
            BoxShadow(
              color: clay.shadowDark.withValues(
                alpha: clay.isDark ? 0.58 : 0.56,
              ),
              offset: const Offset(6, 10),
              blurRadius: 16,
              spreadRadius: -2,
            ),
          ],
          border: Border.all(
            color: clay.innerHighlight.withValues(
              alpha: clay.isDark ? 0.1 : 0.5,
            ),
            width: 1.5,
          ),
        ),
        child: RotationTransition(
          turns: rotation,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const SweepGradient(
                colors: [
                  Color(0xFF1F1C2A),
                  Color(0xFF332D45),
                  Color(0xFF191722),
                  Color(0xFF2E283E),
                  Color(0xFF1F1C2A),
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.16),
                width: 1.5,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                for (final factor in [.92, .83, .74, .65, .56])
                  Container(
                    width: widget.size * factor,
                    height: widget.size * factor,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                        width: 1.4,
                      ),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: clay.accentSoft,
                  ),
                  child: CoverArt(
                    path: widget.artwork,
                    size: widget.size * 0.42,
                    round: true,
                  ),
                ),
                Container(
                  width: (widget.size * 0.055).clamp(8.0, 16.0),
                  height: (widget.size * 0.055).clamp(8.0, 16.0),
                  decoration: BoxDecoration(
                    color: clay.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.black.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Claymorphic segmented selector for switching between List, Vinyl, and Grid views.
class ViewModeSelector extends StatelessWidget {
  const ViewModeSelector({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final PlaylistViewMode mode;
  final ValueChanged<PlaylistViewMode> onChanged;

  static const _items = [
    (PlaylistViewMode.list, 'List', Icons.view_agenda_rounded),
    (PlaylistViewMode.vinyl, 'Vinyl', Icons.album_rounded),
    (PlaylistViewMode.grid, 'Grid', Icons.grid_view_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    return ClaySurface(
      recessed: true,
      radius: 22,
      padding: const EdgeInsets.all(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in _items)
            Expanded(
              child: ClayTap(
                onTap: () => onChanged(item.$1),
                tooltip: '${item.$2} view',
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: mode == item.$1 ? clay.accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: mode == item.$1
                        ? [
                            BoxShadow(
                              color: clay.shadowDark.withValues(
                                alpha: clay.isDark ? 0.45 : 0.32,
                              ),
                              offset: const Offset(0, 2),
                              blurRadius: 5,
                            ),
                          ]
                        : null,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.$3,
                          size: 16,
                          color: mode == item.$1 ? clay.onAccent : clay.muted,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          item.$2,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: mode == item.$1 ? clay.onAccent : clay.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class EmptyCard extends StatelessWidget {
  const EmptyCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.action,
    required this.onPressed,
  });
  final IconData icon;
  final String title, description, action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    return ClaySurface(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          ClaySurface(
            width: 72,
            height: 72,
            radius: 26,
            color: clay.surfaceRecessed,
            depth: 0.7,
            child: Center(child: Icon(icon, size: 34, color: clay.accent)),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(color: clay.muted, height: 1.45),
          ),
          const SizedBox(height: 22),
          ClayButton(label: action, onPressed: onPressed),
        ],
      ),
    );
  }
}

class PageHeading extends StatelessWidget {
  const PageHeading(this.title, this.subtitle, {super.key, this.trailing});
  final String title, subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(height: 6),
                Text(subtitle, style: TextStyle(color: clay.muted)),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
  }
}

/// Time-of-day greeting used on both the launch animation and Home header.
({String greeting, IconData icon, String subtitle}) timeOfDayGreeting([
  DateTime? now,
]) {
  final hour = (now ?? DateTime.now()).hour;
  if (hour >= 5 && hour < 12) {
    return (
      greeting: 'Good Morning',
      icon: Icons.wb_sunny_rounded,
      subtitle: 'Fresh sounds for a bright start.',
    );
  }
  if (hour >= 12 && hour < 17) {
    return (
      greeting: 'Good Afternoon',
      icon: Icons.light_mode_rounded,
      subtitle: 'Keep the rhythm going.',
    );
  }
  if (hour >= 17 && hour < 21) {
    return (
      greeting: 'Good Evening',
      icon: Icons.wb_twilight_rounded,
      subtitle: 'Unwind with your favorite tracks.',
    );
  }
  return (
    greeting: 'Good Night',
    icon: Icons.nights_stay_rounded,
    subtitle: 'Soft melodies for late hours.',
  );
}

String timeLabel(Duration value) =>
    '${value.inMinutes}:${(value.inSeconds % 60).toString().padLeft(2, '0')}';

String relativeTimeLabel(DateTime playedAt, [DateTime? now]) {
  final current = now ?? DateTime.now();
  final diff = current.difference(playedAt);
  if (diff.inSeconds < 60) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays == 1) return 'Yesterday';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[playedAt.month - 1]} ${playedAt.day}';
}
