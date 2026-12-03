import 'package:flutter/material.dart';

/// the color themes you can pick in Profile → Appearance, each one is up to
/// three key colors and the whole scheme (containers, on-colors, dark mode)
/// gets generated from them so contrast stays right whatever you pick. a
/// null [secondary] / [tertiary] means it's derived from [primary] instead
enum AppPalette {
  walkquest('WalkQuest', primary: Color(0xFF0E9F6E)),
  dusk(
    'Dusk',
    primary: Color(0xFF6B4E9B), // moody purple
    secondary: Color(0xFF36393F), // charcoal
    tertiary: Color(0xFFE8B931), // gold
  ),
  lagoon(
    'Lagoon',
    primary: Color(0xFF0E7C86), // deep teal
    secondary: Color(0xFF1F3A5F), // navy
    tertiary: Color(0xFFFF7F50), // coral
  ),
  rosewood(
    'Rosewood',
    primary: Color(0xFFB5485D), // berry rose
    secondary: Color(0xFF3D405B), // slate indigo
    tertiary: Color(0xFF81B29A), // sage
  );

  const AppPalette(this.label, {required this.primary, this.secondary, this.tertiary});

  final String label;
  final Color primary;
  final Color? secondary;
  final Color? tertiary;

  /// true for the hand picked three color palettes, those always render the
  /// exact hues (fidelity) instead of letting Material shift them around
  bool get isCustom => secondary != null || tertiary != null;

  /// the three colors shown on the picker swatch, the key colors themselves
  /// or the generated ones when a palette doesn't set them
  (Color, Color, Color) get swatch {
    final generated = ColorScheme.fromSeed(seedColor: primary);
    return (primary, secondary ?? generated.secondary, tertiary ?? generated.tertiary);
  }
}
