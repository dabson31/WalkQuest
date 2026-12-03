import 'package:flutter/material.dart';

import '../design/platform.dart';
import '../theme/app_palette.dart';

/// appearance settings (Profile → Appearance), the iOS look is the standard
/// one so that's the default, Android and device are there for comparing
@immutable
class AppSettings {
  const AppSettings({
    this.style = PlatformStyle.cupertino,
    this.themeMode = ThemeMode.system,
    this.palette = AppPalette.walkquest,
  });

  /// design language: iOS (default), Android, or follow the device
  final PlatformStyle style;
  final ThemeMode themeMode;
  final AppPalette palette;

  AppSettings copyWith({
    PlatformStyle? style,
    ThemeMode? themeMode,
    AppPalette? palette,
  }) =>
      AppSettings(
        style: style ?? this.style,
        themeMode: themeMode ?? this.themeMode,
        palette: palette ?? this.palette,
      );
}
