import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../design/platform.dart';
import '../theme/app_palette.dart';
import 'app_settings.dart';

/// saves the appearance settings on the phone so the look you picked
/// survives a restart, keys start with ui. and not wq. so "reset live data"
/// doesn't wipe your theme along with your steps
class SettingsStore {
  SettingsStore(this._prefs);

  final SharedPreferences _prefs;

  static const _style = 'ui.style';
  static const _themeMode = 'ui.themeMode';
  static const _palette = 'ui.palette';

  /// anything missing or unknown (old app version, renamed value) just falls
  /// back to the default for that field
  AppSettings load() {
    const fallback = AppSettings();
    return AppSettings(
      style: PlatformStyle.values.asNameMap()[_prefs.getString(_style)] ?? fallback.style,
      themeMode: ThemeMode.values.asNameMap()[_prefs.getString(_themeMode)] ?? fallback.themeMode,
      palette: AppPalette.values.asNameMap()[_prefs.getString(_palette)] ?? fallback.palette,
    );
  }

  Future<void> save(AppSettings settings) async {
    await _prefs.setString(_style, settings.style.name);
    await _prefs.setString(_themeMode, settings.themeMode.name);
    await _prefs.setString(_palette, settings.palette.name);
  }
}
