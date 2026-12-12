import 'package:flutter/material.dart';

import 'platform.dart';

/// shape tokens, the same radii on both platforms so nothing turns into a
/// pill by accident. controls 12, cards 16, the one hero card 20, small
/// tiles inside a card 10. iOS draws them as continuous superellipse
/// corners to match the hardware curves, Android as plain rounded rects
class AppShapes {
  AppShapes._();

  static const double control = 12;

  static double cardRadius(BuildContext context, {bool hero = false}) =>
      hero ? 20 : 16;

  static ShapeBorder card(
    BuildContext context, {
    double? radius,
    bool hero = false,
    BorderSide side = BorderSide.none,
  }) {
    final r = radius ?? cardRadius(context, hero: hero);
    return context.isCupertino
        ? RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(r), side: side)
        : RoundedRectangleBorder(borderRadius: BorderRadius.circular(r), side: side);
  }

  /// small "icon tile" shape (league avatars, reward icons)
  static ShapeBorder iconTile(BuildContext context) => context.isCupertino
      ? RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(10))
      : RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
}
