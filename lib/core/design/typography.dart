import 'package:flutter/material.dart';

/// the few heavier styles, 600 for hero numbers and page level headlines
/// and 500 for titles and labels, nothing above 600 anywhere. hierarchy
/// comes from size and color first, slight negative tracking only on the
/// big display sizes
extension EmphasizedText on TextTheme {
  TextStyle get displayMediumEmphasized =>
      displayMedium!.copyWith(fontWeight: FontWeight.w600, letterSpacing: -1);
  TextStyle get displaySmallEmphasized =>
      displaySmall!.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.6);
  TextStyle get headlineLargeEmphasized =>
      headlineLarge!.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.4);
  TextStyle get headlineMediumEmphasized =>
      headlineMedium!.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.2);
  TextStyle get headlineSmallEmphasized =>
      headlineSmall!.copyWith(fontWeight: FontWeight.w600);
  TextStyle get titleLargeEmphasized =>
      titleLarge!.copyWith(fontWeight: FontWeight.w600);
  TextStyle get titleMediumEmphasized =>
      titleMedium!.copyWith(fontWeight: FontWeight.w500);
  TextStyle get titleSmallEmphasized =>
      titleSmall!.copyWith(fontWeight: FontWeight.w500);
  TextStyle get labelLargeEmphasized =>
      labelLarge!.copyWith(fontWeight: FontWeight.w500);
}

extension TabularNumbers on TextStyle {
  /// same-width digits so counters don't wiggle while they change
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// codes people read out loud or type, invite codes and reward codes,
  /// in the platform mono so 0 and O can't be mixed up
  TextStyle get mono => copyWith(
        fontFamily: 'Menlo',
        fontFamilyFallback: const ['monospace', 'Courier'],
        letterSpacing: 1,
      );
}
