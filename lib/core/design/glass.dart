import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

/// Liquid Glass style surface for the iOS controls layer ONLY, so tab bar,
/// toolbar buttons, sidebar, sheets. never use it on content like cards,
/// rows or backgrounds and never put glass on top of glass. group nearby
/// controls inside one [Glass] (like SwiftUI's GlassEffectContainer) so
/// it's one blur pass and one shape. Flutter has no reduce transparency
/// flag so when the user turns on Increase Contrast we fall back to an
/// opaque outlined surface instead
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = 28,
    this.capsule = false,
    this.strong = false,
  });

  final Widget child;
  final double radius;

  /// fully rounded ends (tab bars, buttons)
  final bool capsule;

  /// less see-through, for larger surfaces with text on them (sheets)
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final opaque = MediaQuery.highContrastOf(context);

    final side = BorderSide(
      color: opaque
          ? scheme.outline
          : Colors.white.withValues(alpha: dark ? 0.14 : 0.55),
      width: opaque ? 1 : 0.7,
    );
    final ShapeBorder shape = capsule
        ? StadiumBorder(side: side)
        : RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(radius),
            side: side,
          );

    final base = dark ? const Color(0xFF1C1C1E) : Colors.white;
    final alpha = strong ? 0.82 : 0.6;

    final decoration = opaque
        ? ShapeDecoration(shape: shape, color: scheme.surfaceContainerHigh)
        : ShapeDecoration(
            shape: shape,
            // brighter at the top = soft specular highlight
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                base.withValues(alpha: alpha + 0.12),
                base.withValues(alpha: alpha),
              ],
            ),
          );

    final surface = DecoratedBox(decoration: decoration, child: child);
    if (opaque) return surface;

    return ClipPath(
      clipper: ShapeBorderClipper(shape: shape),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: surface,
      ),
    );
  }
}

/// 44×44pt round glass button (back button, single toolbar action)
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Glass(
      capsule: true,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, size: 22),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      ),
    );
  }
}
