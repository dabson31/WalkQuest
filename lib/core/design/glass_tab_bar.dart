import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'glass.dart';
import 'motion.dart';

class GlassTabItem {
  const GlassTabItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// iOS 26 style floating tab bar, one glass capsule above the content that
/// shrinks to just icons when you scroll down ([compact]) and comes back
/// when you scroll up, only the selected tab gets tinted
class GlassTabBar extends StatelessWidget {
  const GlassTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.compact,
  });

  final List<GlassTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool compact;

  /// height the content must leave free at the bottom (without safe area)
  static const double reservedHeight = 76;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, bottom > 0 ? bottom : 12),
        child: Center(
          child: SpringBuilder(
            value: compact ? 1 : 0,
            spring: (m) => m.defaultSpatial,
            builder: (context, t, _) {
              final c = t.clamp(0.0, 1.0);
              return Glass(
                capsule: true,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < items.length; i++)
                        _TabButton(
                          item: items[i],
                          selected: i == selectedIndex,
                          compactness: c,
                          onTap: () => onSelected(i),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.item,
    required this.selected,
    required this.compactness,
    required this.onTap,
  });

  final GlassTabItem item;
  final bool selected;
  final double compactness; // 0 = full, 1 = compact
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final labelVisibility = 1 - compactness;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SpringBuilder(
          value: selected ? 1 : 0,
          spring: (m) => m.fastEffects,
          builder: (context, s, _) {
            final sel = s.clamp(0.0, 1.0);
            final color = Color.lerp(scheme.onSurface, scheme.primary, sel)!;
            return Container(
              width: lerpDouble(78, 52, compactness),
              height: lerpDouble(58, 48, compactness),
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                color: scheme.primary.withValues(alpha: 0.14 * sel),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(selected ? item.selectedIcon : item.icon, color: color, size: 24),
                  ClipRect(
                    child: Align(
                      heightFactor: labelVisibility,
                      child: Opacity(
                        opacity: labelVisibility,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            item.label,
                            maxLines: 1,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
