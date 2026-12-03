import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'bootstrap.dart';
import 'core/design/platform.dart';
import 'core/state/app_scope.dart';
import 'core/state/app_settings.dart';
import 'core/state/app_state.dart';
import 'core/theme/app_theme.dart';
import 'features/shell/home_shell.dart';

/// root widget, picks the design language (Android Material 3 Expressive or
/// iOS Liquid Glass style), light/dark theme and dynamic color. pass a
/// [session] for the real app so live/demo mode can be switched at runtime
/// (see main.dart), or a single [state] in tests, and with neither it just
/// runs in demo mode
class WalkQuestApp extends StatefulWidget {
  const WalkQuestApp({
    super.key,
    this.session,
    this.state,
    this.useDynamicColor = false,
  });

  final AppSession? session;
  final AppState? state;

  /// use the wallpaper-based palette on Android 12+ (Material You)
  final bool useDynamicColor;

  @override
  State<WalkQuestApp> createState() => _WalkQuestAppState();
}

class _WalkQuestAppState extends State<WalkQuestApp> {
  /// only used when there is no session
  AppState? _ownState;

  @override
  void initState() {
    super.initState();
    if (widget.session == null) {
      _ownState = (widget.state ?? createDemoState())..init();
    }
  }

  @override
  void dispose() {
    _ownState?.dispose();
    widget.session?.dispose();
    super.dispose();
  }

  Widget _app(AppSettings settings, {Color? lightSeed, Color? darkSeed}) {
    final platform = settings.style.resolve(defaultTargetPlatform);
    return MaterialApp(
      title: 'WalkQuest',
      debugShowCheckedModeBanner: false,
      themeMode: settings.themeMode,
      theme: AppTheme.build(
        brightness: Brightness.light,
        platform: platform,
        palette: settings.palette,
        dynamicSeed: lightSeed,
      ),
      darkTheme: AppTheme.build(
        brightness: Brightness.dark,
        platform: platform,
        palette: settings.palette,
        dynamicSeed: darkSeed,
      ),
      home: const HomeShell(),
    );
  }

  Widget _scoped(AppState state) {
    return AppScope(
      state: state,
      child: ValueListenableBuilder<AppSettings>(
        valueListenable: state.settings,
        builder: (context, settings, _) {
          if (!widget.useDynamicColor) return _app(settings);
          return DynamicColorBuilder(
            builder: (lightDynamic, darkDynamic) => _app(
              settings,
              lightSeed: lightDynamic?.primary,
              darkSeed: darkDynamic?.primary,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    if (session == null) return _scoped(_ownState!);
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) => SessionScope(
        session: session,
        child: _scoped(session.state),
      ),
    );
  }
}
