import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walkquest/core/design/platform.dart';
import 'package:walkquest/core/state/app_settings.dart';
import 'package:walkquest/core/theme/app_palette.dart';
import 'package:walkquest/core/theme/app_theme.dart';

void main() {
  test('iOS is the default look and WalkQuest the default palette', () {
    const settings = AppSettings();
    expect(settings.style, PlatformStyle.cupertino);
    expect(settings.palette, AppPalette.walkquest);
  });

  test('every palette builds in light and dark on both design languages', () {
    for (final palette in AppPalette.values) {
      for (final brightness in Brightness.values) {
        for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
          final theme = AppTheme.build(
            brightness: brightness,
            platform: platform,
            palette: palette,
          );
          expect(theme.colorScheme.brightness, brightness);
        }
      }
    }
  });

  test('dusk keeps its purple, charcoal and gold roles', () {
    final s = AppTheme.colorScheme(
      palette: AppPalette.dusk,
      brightness: Brightness.light,
      ios: true,
    );
    final primary = HSLColor.fromColor(s.primary);
    final secondary = HSLColor.fromColor(s.secondary);
    final tertiary = HSLColor.fromColor(s.tertiaryContainer);

    expect(primary.hue, inInclusiveRange(250, 290)); // purple
    expect(secondary.saturation, lessThan(0.15)); // charcoal grey
    expect(tertiary.hue, inInclusiveRange(35, 55)); // gold
  });

  test('a picked palette beats wallpaper colors, WalkQuest uses them', () {
    const wallpaper = Color(0xFF2255CC);
    final picked = AppTheme.colorScheme(
      palette: AppPalette.lagoon,
      brightness: Brightness.light,
      ios: false,
      dynamicSeed: wallpaper,
    );
    final standard = AppTheme.colorScheme(
      palette: AppPalette.walkquest,
      brightness: Brightness.light,
      ios: false,
      dynamicSeed: wallpaper,
    );
    expect(picked.primary, isNot(standard.primary));
    expect(HSLColor.fromColor(standard.primary).hue, inInclusiveRange(200, 240));
  });
}
