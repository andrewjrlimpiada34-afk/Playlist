import 'package:flutter/material.dart';
import '../../app/theme/playlist_theme.dart';

/// Soft inflated 3D claymorphic surface with layered outer drop shadows
/// and subtle inner top-left highlight / bottom-right pillow bevel.
class ClaySurface extends StatelessWidget {
  const ClaySurface({
    super.key,
    required this.child,
    this.color,
    this.radius = 28,
    this.borderRadius,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.depth = 1.0,
    this.recessed = false,
    this.accented = false,
    this.clipBehavior = Clip.antiAlias,
  });

  final Widget child;
  final Color? color;
  final double radius;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final double depth;
  final bool recessed;
  final bool accented;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    final resolvedRadius = borderRadius ?? BorderRadius.circular(radius);
    final baseColor =
        color ??
        (accented
            ? clay.accent
            : recessed
            ? clay.surfaceRecessed
            : clay.surface);

    final topColor = Color.lerp(
      baseColor,
      accented ? Colors.white : clay.innerHighlight,
      recessed ? 0.0 : (accented ? 0.10 : (clay.isDark ? 0.05 : 0.16)),
    )!;
    final bottomColor = Color.lerp(
      baseColor,
      accented ? Colors.black : clay.innerShadow,
      recessed ? 0.12 : (accented ? 0.14 : 0.14),
    )!;

    final shadowAlpha = clay.isDark ? 0.52 : 0.52;
    final outerShadows = recessed
        ? const <BoxShadow>[]
        : <BoxShadow>[
            BoxShadow(
              color: clay.shadowDark.withValues(alpha: shadowAlpha),
              offset: Offset(4 * depth, 7 * depth),
              blurRadius: 12 * depth,
              spreadRadius: -2,
            ),
          ];

    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: resolvedRadius,
        boxShadow: outerShadows,
      ),
      child: ClipRRect(
        borderRadius: resolvedRadius,
        clipBehavior: clipBehavior,
        child: CustomPaint(
          foregroundPainter: _ClayBevelPainter(
            borderRadius: resolvedRadius,
            shade: accented
                ? Colors.black.withValues(alpha: 0.14)
                : clay.innerShadow.withValues(alpha: clay.isDark ? 0.42 : 0.48),
            recessed: recessed,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: resolvedRadius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: recessed
                    ? [bottomColor, topColor]
                    : [topColor, baseColor, bottomColor],
              ),
              border: Border.all(
                color: accented
                    ? Colors.white.withValues(alpha: 0.12)
                    : clay.innerHighlight.withValues(
                        alpha: clay.isDark ? 0.08 : 0.55,
                      ),
                width: 1.0,
              ),
            ),
            child: padding == null
                ? child
                : Padding(padding: padding!, child: child),
          ),
        ),
      ),
    );
  }
}

class _ClayBevelPainter extends CustomPainter {
  const _ClayBevelPainter({
    required this.borderRadius,
    required this.shade,
    required this.recessed,
  });

  final BorderRadius borderRadius;
  final Color shade;
  final bool recessed;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect);

    canvas.save();
    canvas.clipRRect(rrect);

    // Subtle matte inner clay bevel shade (no white glow halo)
    final shadePaint = Paint()
      ..color = shade
      ..style = PaintingStyle.stroke
      ..strokeWidth = recessed ? 3.5 : 3.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
    canvas.drawRRect(
      rrect.shift(recessed ? const Offset(2.0, 2.0) : const Offset(-2.0, -2.5)),
      shadePaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(_ClayBevelPainter old) =>
      old.borderRadius != borderRadius ||
      old.shade != shade ||
      old.recessed != recessed;
}

/// Squishy press feedback wrapper for claymorphic controls.
class ClayTap extends StatefulWidget {
  const ClayTap({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.borderRadius,
    this.tooltip,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final BorderRadius? borderRadius;
  final String? tooltip;

  @override
  State<ClayTap> createState() => _ClayTapState();
}

class _ClayTapState extends State<ClayTap> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    final reduce = MediaQuery.disableAnimationsOf(context);
    Widget content = AnimatedScale(
      scale: _pressed && enabled && !reduce ? 0.955 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: enabled ? 1.0 : 0.52,
        duration: const Duration(milliseconds: 140),
        child: widget.child,
      ),
    );

    content = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _setPressed(true) : null,
      onTapUp: enabled ? (_) => _setPressed(false) : null,
      onTapCancel: enabled ? () => _setPressed(false) : null,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: content,
    );

    if (widget.tooltip != null) {
      content = Tooltip(message: widget.tooltip!, child: content);
    }
    return content;
  }
}

/// Tactile primary or neutral claymorphic button.
class ClayButton extends StatelessWidget {
  const ClayButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.primary = true,
    this.compact = false,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool primary;
  final bool compact;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    final fg = primary ? clay.onAccent : clay.ink;
    final textWidget = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: fg,
        fontWeight: FontWeight.w800,
        fontSize: compact ? 13 : 14.5,
        letterSpacing: -0.2,
      ),
    );
    final body = ClaySurface(
      accented: primary,
      radius: compact ? 18 : 22,
      depth: compact ? 0.72 : 0.9,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 14 : 20,
        vertical: compact ? 10 : 14,
      ),
      child: LayoutBuilder(
        builder: (_, constraints) => Row(
          mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: compact ? 18 : 20, color: fg),
              const SizedBox(width: 8),
            ],
            if (expanded || constraints.hasBoundedWidth)
              Flexible(child: textWidget)
            else
              textWidget,
          ],
        ),
      ),
    );

    return ClayTap(
      onTap: onPressed,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        label: label,
        child: body,
      ),
    );
  }
}

/// Circular or squircle claymorphic icon button with optional selection glow or badge.
class ClayIconButton extends StatelessWidget {
  const ClayIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 44,
    this.iconSize = 21,
    this.accented = false,
    this.selected = false,
    this.round = true,
    this.badgeCount,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final double iconSize;
  final bool accented;
  final bool selected;
  final bool round;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    final isAccent = accented || selected;
    final fg = isAccent ? clay.onAccent : clay.ink;
    Widget button = ClaySurface(
      width: size,
      height: size,
      radius: round ? size / 2 : 16,
      accented: isAccent,
      depth: accented ? 1.0 : 0.75,
      child: Center(
        child: Icon(icon, size: iconSize, color: fg),
      ),
    );

    if (badgeCount != null && badgeCount! > 0) {
      button = Stack(
        clipBehavior: Clip.none,
        children: [
          button,
          Positioned(
            right: -3,
            top: -3,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5.5, vertical: 2),
              decoration: BoxDecoration(
                color: clay.accent,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: clay.surfaceElevated, width: 1.5),
              ),
              child: Text(
                badgeCount! > 99 ? '99+' : '$badgeCount',
                style: TextStyle(
                  color: clay.onAccent,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return ClayTap(
      onTap: onPressed,
      tooltip: tooltip,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        label: tooltip,
        child: button,
      ),
    );
  }
}

/// Compact pill chip in claymorphic style.
class ClayPill extends StatelessWidget {
  const ClayPill({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.selected = false,
    this.padding,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool selected;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    final fg = selected ? clay.onAccent : clay.ink;
    final widget = ClaySurface(
      accented: selected,
      radius: 99,
      depth: selected ? 0.85 : 0.6,
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: selected ? clay.onAccent : clay.accent),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    return onTap == null ? widget : ClayTap(onTap: onTap, child: widget);
  }
}

/// Recessed clay search/input box.
class ClayInputBox extends StatelessWidget {
  const ClayInputBox({super.key, required this.child, this.radius = 22});

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) =>
      ClaySurface(recessed: true, radius: radius, depth: 0.6, child: child);
}
