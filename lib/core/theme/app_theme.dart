import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'app_palette.dart';
import 'brand_colors.dart';

/// builds the light/dark themes for either design language and any
/// [AppPalette]. Android (Material 3 Expressive) gets wallpaper based
/// dynamic color when available (Android 12+, WalkQuest palette only, a
/// palette you picked yourself always wins) and the palette otherwise,
/// the full surface container ladder for depth, pill buttons that square off when pressed,
/// secondary colored nav labels and predictive back. iOS (Liquid Glass
/// style) gets brand faithful colors, grouped backgrounds (#F2F2F7 /
/// black), capsule buttons and Cupertino page transitions
class AppTheme {
  AppTheme._();

  static ThemeData build({
    required Brightness brightness,
    required TargetPlatform platform,
    AppPalette palette = AppPalette.walkquest,
    Color? dynamicSeed,
  }) {
    final ios = platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
    final dark = brightness == Brightness.dark;

    var scheme = colorScheme(
      palette: palette,
      brightness: brightness,
      ios: ios,
      dynamicSeed: dynamicSeed,
    );
    // surfaces stay neutral grey on both platforms, the palette only
    // shows up in the accent, the charts and the moments
    scheme = _iosSurfaces(scheme, dark);

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      platform: platform,
    );
    final text = base.textTheme;

    // every button shares the control radius, no pills, no shape morph
    final OutlinedBorder controlShape = ios
        ? RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(12))
        : RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    final buttonShape = WidgetStatePropertyAll<OutlinedBorder>(controlShape);
    final buttonText = WidgetStatePropertyAll(
      text.labelLarge?.copyWith(fontWeight: FontWeight.w500),
    );
    const minButton = WidgetStatePropertyAll(Size(64, 48));

    return base.copyWith(
      extensions: [dark ? BrandColors.dark : BrandColors.light],
      scaffoldBackgroundColor: scheme.surface,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.secondaryContainer,
        indicatorShape: const StadiumBorder(),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return text.labelMedium?.copyWith(
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? scheme.secondary : scheme.onSurfaceVariant,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.secondaryContainer,
        indicatorShape: const StadiumBorder(),
        selectedLabelTextStyle: text.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: scheme.secondary,
        ),
        unselectedLabelTextStyle:
            text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          shape: buttonShape,
          minimumSize: minButton,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          shape: buttonShape,
          minimumSize: minButton,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(minimumSize: minButton, textStyle: buttonText),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
      ),
      inputDecorationTheme: ios
          ? InputDecorationTheme(
              filled: true,
              fillColor: scheme.surfaceContainerHighest,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            )
          : InputDecorationTheme(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.6),
        space: 1,
      ),
    );
  }

  /// the generated color roles for a palette. primary comes from the main
  /// seed, then secondary and tertiary (when the palette sets them) get
  /// their own tonal palettes so the purple stays purple, the charcoal stays
  /// charcoal and the gold stays gold, in light and dark
  static ColorScheme colorScheme({
    required AppPalette palette,
    required Brightness brightness,
    required bool ios,
    Color? dynamicSeed,
  }) {
    final useWallpaper = !ios && dynamicSeed != null && palette == AppPalette.walkquest;
    final variant = (ios || palette.isCustom)
        ? DynamicSchemeVariant.fidelity
        : DynamicSchemeVariant.vibrant;

    var scheme = ColorScheme.fromSeed(
      seedColor: useWallpaper ? dynamicSeed : palette.primary,
      brightness: brightness,
      dynamicSchemeVariant: variant,
    );
    if (useWallpaper) return scheme;

    ColorScheme role(Color seed) => ColorScheme.fromSeed(
          seedColor: seed,
          brightness: brightness,
          dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
        );
    if (palette.secondary case final seed?) {
      final r = role(seed);
      scheme = scheme.copyWith(
        secondary: r.primary,
        onSecondary: r.onPrimary,
        secondaryContainer: r.primaryContainer,
        onSecondaryContainer: r.onPrimaryContainer,
        secondaryFixed: r.primaryFixed,
        secondaryFixedDim: r.primaryFixedDim,
        onSecondaryFixed: r.onPrimaryFixed,
        onSecondaryFixedVariant: r.onPrimaryFixedVariant,
      );
    }
    if (palette.tertiary case final seed?) {
      final r = role(seed);
      scheme = scheme.copyWith(
        tertiary: r.primary,
        onTertiary: r.onPrimary,
        tertiaryContainer: r.primaryContainer,
        onTertiaryContainer: r.onPrimaryContainer,
        tertiaryFixed: r.primaryFixed,
        tertiaryFixedDim: r.primaryFixedDim,
        onTertiaryFixed: r.onPrimaryFixed,
        onTertiaryFixedVariant: r.onPrimaryFixedVariant,
      );
    }
    return scheme;
  }

  /// iOS grouped-list surfaces (system grouped background colors)
  static ColorScheme _iosSurfaces(ColorScheme s, bool dark) => dark
      ? s.copyWith(
          surface: Colors.black,
          surfaceContainerLowest: const Color(0xFF0C0C0E),
          surfaceContainerLow: const Color(0xFF1C1C1E),
          surfaceContainer: const Color(0xFF242426),
          surfaceContainerHigh: const Color(0xFF2C2C2E),
          surfaceContainerHighest: const Color(0xFF3A3A3C),
        )
      : s.copyWith(
          surface: const Color(0xFFF2F2F7),
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: Colors.white,
          surfaceContainer: const Color(0xFFF7F7FA),
          surfaceContainerHigh: const Color(0xFFE9E9EE),
          surfaceContainerHighest: const Color(0xFFE3E3E8),
        );
}
