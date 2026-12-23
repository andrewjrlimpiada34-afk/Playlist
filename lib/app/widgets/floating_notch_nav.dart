import 'package:flutter/material.dart';
import '../theme/playlist_theme.dart';
import '../../core/widgets/clay_widgets.dart';

class FloatingNavItem {
  const FloatingNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Sculpted claymorphic floating-notch navigation bar hovering cleanly above
/// the bottom edge of the screen.
class FloatingNotchNavBar extends StatelessWidget {
  const FloatingNotchNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.items,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<FloatingNavItem> items;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    final reduce = MediaQuery.disableAnimationsOf(context);

    return Center(
      heightFactor: 1.0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              // Subtle floating clay notch lip along the top center
              Positioned(
                top: -6,
                child: Container(
                  width: 56,
                  height: 12,
                  decoration: BoxDecoration(
                    color: clay.navSurface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(14),
                    ),
                    border: Border(
                      top: BorderSide(
                        color: clay.innerHighlight.withValues(
                          alpha: clay.isDark ? 0.2 : 0.9,
                        ),
                        width: 1.2,
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: clay.shadowDark.withValues(
                          alpha: clay.isDark ? 0.35 : 0.28,
                        ),
                        blurRadius: 6,
                        offset: const Offset(0, -1),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: 24,
                      height: 3.5,
                      decoration: BoxDecoration(
                        color: clay.accentSoft.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                ),
              ),
              // Main floating clay pill dock
              ClaySurface(
                color: clay.navSurface,
                radius: 34,
                depth: 1.2,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(
                        child: _NotchTabButton(
                          item: items[i],
                          selected: i == selectedIndex,
                          reduceMotion: reduce,
                          onTap: () => onSelected(i),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotchTabButton extends StatelessWidget {
  const _NotchTabButton({
    required this.item,
    required this.selected,
    required this.reduceMotion,
    required this.onTap,
  });

  final FloatingNavItem item;
  final bool selected;
  final bool reduceMotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final clay = context.clay;
    final fg = selected ? clay.onAccent : clay.muted;

    return ClayTap(
      onTap: onTap,
      tooltip: item.label,
      child: Semantics(
        button: true,
        selected: selected,
        label: item.label,
        child: AnimatedContainer(
          duration: Duration(milliseconds: reduceMotion ? 0 : 210),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: selected
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(clay.accent, Colors.white, 0.16)!,
                      clay.accent,
                    ],
                  )
                : null,
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: clay.shadowDark.withValues(
                        alpha: clay.isDark ? 0.48 : 0.36,
                      ),
                      offset: const Offset(0, 3),
                      blurRadius: 6,
                      spreadRadius: -1,
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? item.activeIcon : item.icon,
                size: selected ? 22 : 21,
                color: fg,
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: fg,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
