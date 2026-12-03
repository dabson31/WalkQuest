import 'package:flutter/material.dart';

/// emphasized type styles (heavier weights) for the editorial moments, hero
/// numbers, headlines, key calls to action, everything else stays on the
/// regular scale so the contrast gives it rhythm
extension EmphasizedText on TextTheme {
  TextStyle get displayMediumEmphasized =>
      displayMedium!.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1);
  TextStyle get displaySmallEmphasized =>
      displaySmall!.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.8);
  TextStyle get headlineLargeEmphasized =>
      headlineLarge!.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.6);
  TextStyle get headlineMediumEmphasized =>
      headlineMedium!.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.4);
  TextStyle get headlineSmallEmphasized =>
      headlineSmall!.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.3);
  TextStyle get titleLargeEmphasized =>
      titleLarge!.copyWith(fontWeight: FontWeight.w700);
  TextStyle get titleMediumEmphasized =>
      titleMedium!.copyWith(fontWeight: FontWeight.w700);
  TextStyle get titleSmallEmphasized =>
      titleSmall!.copyWith(fontWeight: FontWeight.w700);
  TextStyle get labelLargeEmphasized =>
      labelLarge!.copyWith(fontWeight: FontWeight.w700);
}

extension TabularNumbers on TextStyle {
  /// same-width digits so counters don't wiggle while they change
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
