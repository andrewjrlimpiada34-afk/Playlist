import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/playlist_theme.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../core/widgets/music_widgets.dart';

/// Animated launch overlay showing the 3D clay logo springing in,
/// followed by a time-of-day greeting (`Good Morning/Night, <Name>`).
class SplashIntroOverlay extends StatefulWidget {
  const SplashIntroOverlay({
    super.key,
    required this.userName,
    required this.reduceMotion,
    required this.onFinished,
    this.now,
  });

  final String userName;
  final bool reduceMotion;
  final VoidCallback onFinished;
  final DateTime? now;

  @override
  State<SplashIntroOverlay> createState() => _SplashIntroOverlayState();
}

class _SplashIntroOverlayState extends State<SplashIntroOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.reduceMotion ? 550 : 2500),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _finish();
      }
    });
    _controller.forward();
  }

  void _finish() {
    if (_completed) return;
    _completed = true;
    widget.onFinished();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    final info = timeOfDayGreeting(widget.now);
    final disableAnim =
        widget.reduceMotion || MediaQuery.disableAnimationsOf(context);

    final logoScale = disableAnim
        ? const AlwaysStoppedAnimation<double>(1.0)
        : TweenSequence<double>([
            TweenSequenceItem(
              tween: Tween(
                begin: 0.38,
                end: 1.08,
              ).chain(CurveTween(curve: Curves.easeOutBack)),
              weight: 32,
            ),
            TweenSequenceItem(
              tween: Tween(
                begin: 1.08,
                end: 1.0,
              ).chain(CurveTween(curve: Curves.easeInOutCubic)),
              weight: 14,
            ),
            TweenSequenceItem(tween: ConstantTween(1.0), weight: 54),
          ]).animate(_controller);

    final logoTilt = disableAnim
        ? const AlwaysStoppedAnimation<double>(0.0)
        : TweenSequence<double>([
            TweenSequenceItem(
              tween: Tween(
                begin: -0.14,
                end: 0.04,
              ).chain(CurveTween(curve: Curves.easeOutCubic)),
              weight: 28,
            ),
            TweenSequenceItem(
              tween: Tween(
                begin: 0.04,
                end: 0.0,
              ).chain(CurveTween(curve: Curves.easeInOut)),
              weight: 18,
            ),
            TweenSequenceItem(tween: ConstantTween(0.0), weight: 54),
          ]).animate(_controller);

    final logoFloatY = disableAnim
        ? const AlwaysStoppedAnimation<double>(0.0)
        : Tween<double>(begin: 24, end: 0).animate(
            CurvedAnimation(
              parent: _controller,
              curve: const Interval(0.0, 0.36, curve: Curves.easeOutCubic),
            ),
          );

    final ringScale = disableAnim
        ? const AlwaysStoppedAnimation<double>(1.0)
        : Tween<double>(begin: 0.5, end: 1.75).animate(
            CurvedAnimation(
              parent: _controller,
              curve: const Interval(0.08, 0.58, curve: Curves.easeOutCubic),
            ),
          );

    final ringOpacity = disableAnim
        ? const AlwaysStoppedAnimation<double>(0.0)
        : TweenSequence<double>([
            TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.55), weight: 20),
            TweenSequenceItem(tween: Tween(begin: 0.55, end: 0.0), weight: 45),
            TweenSequenceItem(tween: ConstantTween(0.0), weight: 35),
          ]).animate(_controller);

    final greetingOpacity = disableAnim
        ? const AlwaysStoppedAnimation<double>(1.0)
        : CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.28, 0.54, curve: Curves.easeOutCubic),
          );

    final greetingSlide = disableAnim
        ? const AlwaysStoppedAnimation<Offset>(Offset.zero)
        : Tween<Offset>(begin: const Offset(0, 0.24), end: Offset.zero).animate(
            CurvedAnimation(
              parent: _controller,
              curve: const Interval(0.28, 0.58, curve: Curves.easeOutCubic),
            ),
          );

    final exitOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.84, 1.0, curve: Curves.easeInCubic),
      ),
    );

    final exitScale = disableAnim
        ? const AlwaysStoppedAnimation<double>(1.0)
        : Tween<double>(begin: 1.0, end: 1.04).animate(
            CurvedAnimation(
              parent: _controller,
              curve: const Interval(0.84, 1.0, curve: Curves.easeInCubic),
            ),
          );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _finish,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => FadeTransition(
          opacity: exitOpacity,
          child: ScaleTransition(
            scale: exitScale,
            child: Material(
              color: Colors.transparent,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [clay.canvas, clay.canvasAlt, clay.canvas],
                  ),
                ),
                child: SafeArea(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Center logo + greeting choreography
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 170,
                              height: 170,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Expanding soft clay pulse halo
                                  Opacity(
                                    opacity: ringOpacity.value,
                                    child: Transform.scale(
                                      scale: ringScale.value,
                                      child: Container(
                                        width: 120,
                                        height: 120,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: clay.accentSoft,
                                            width: 4,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Bouncing clay logo pedestal
                                  Transform.translate(
                                    offset: Offset(0, logoFloatY.value),
                                    child: Transform.rotate(
                                      angle: logoTilt.value * math.pi,
                                      child: Transform.scale(
                                        scale: logoScale.value,
                                        child: ClaySurface(
                                          width: 128,
                                          height: 128,
                                          radius: 38,
                                          color: clay.surfaceElevated,
                                          depth: 1.25,
                                          child: const Center(
                                            child: AppLogoMark(size: 86),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            FadeTransition(
                              opacity: greetingOpacity,
                              child: SlideTransition(
                                position: greetingSlide,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ClayPill(
                                      icon: info.icon,
                                      label: 'PLAYLIST',
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 7,
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    Text(
                                      '${info.greeting},',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                            color: clay.muted,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      widget.userName,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineLarge
                                          ?.copyWith(
                                            color: clay.accent,
                                            fontSize: 36,
                                            fontWeight: FontWeight.w900,
                                          ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      info.subtitle,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: clay.muted,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        bottom: 24,
                        child: FadeTransition(
                          opacity: greetingOpacity,
                          child: Text(
                            'Tap anywhere to enter',
                            style: TextStyle(
                              color: clay.muted.withValues(alpha: 0.72),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
