import 'package:flutter/material.dart';

import 'platform.dart';

/// shape tokens. Android (M3 Expressive) is all about contrast, pill chips
/// and buttons, rounded cards, bigger radii for hero surfaces and
/// expressive shapes (bursts, cookies, polygons) for small badge moments.
/// iOS uses continuous superellipse corners that match the hardware curves
class AppShapes {
  AppShapes._();

  static double cardRadius(BuildContext context, {bool hero = false}) {
    if (context.isCupertino) return hero ? 26 : 22;
    return hero ? 28 : 16;
  }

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

  /// small "icon tile" shape (stat tiles, reward icons)
  static ShapeBorder iconTile(BuildContext context) => context.isCupertino
      ? RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(10))
      : RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));

  // expressive badge shapes, Android only. StarBorder rule: pointRounding
  // + valleyRounding has to be <= 1 or it crashes
  static const ShapeBorder softBurst = StarBorder(
    points: 10,
    innerRadiusRatio: 0.82,
    pointRounding: 0.6,
    valleyRounding: 0.4,
  );

  static const ShapeBorder cookie = StarBorder(
    points: 7,
    innerRadiusRatio: 0.86,
    pointRounding: 0.5,
    valleyRounding: 0.5,
  );

  static const ShapeBorder pentagon = StarBorder.polygon(
    sides: 5,
    pointRounding: 0.45,
  );

  /// goal-reached badge: a 9-sided cookie (morphs from a circle)
  static const ShapeBorder cookie9 = StarBorder(
    points: 9,
    innerRadiusRatio: 0.84,
    pointRounding: 0.5,
    valleyRounding: 0.5,
  );
}
