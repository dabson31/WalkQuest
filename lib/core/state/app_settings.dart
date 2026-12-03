import 'package:flutter/material.dart';

import '../design/platform.dart';

/// appearance settings (Profile → Appearance)
@immutable
class AppSettings {
  const AppSettings({
    this.style = PlatformStyle.auto,
    this.themeMode = ThemeMode.system,
  });

  /// design language: follow the device, or preview Android / iOS
  final PlatformStyle style;
  final ThemeMode themeMode;

  AppSettings copyWith({PlatformStyle? style, ThemeMode? themeMode}) =>
      AppSettings(
        style: style ?? this.style,
        themeMode: themeMode ?? this.themeMode,
      );
}
