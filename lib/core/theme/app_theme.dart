import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'brand_colors.dart';

/// builds the light/dark themes for either design language. Android
/// (Material 3 Expressive) gets wallpaper based dynamic color when
/// available (Android 12+) and brand green otherwise, the full surface
/// container ladder for depth, pill buttons that square off when pressed,
/// secondary colored nav labels and predictive back. iOS (Liquid Glass
/// style) gets brand faithful colors, grouped backgrounds (#F2F2F7 /
/// black), capsule buttons and Cupertino page transitions
class AppTheme {
  AppTheme._();

  static const Color brand = Color(0xFF0E9F6E);

  static ThemeData build({
    required Brightness brightness,
    required TargetPlatform platform,
    Color? dynamicSeed,
  }) {
    final ios = platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
    final dark = brightness == Brightness.dark;

    var scheme = ColorScheme.fromSeed(
      seedColor: (!ios && dynamicSeed != null) ? dynamicSeed : brand,
      brightness: brightness,
      dynamicSchemeVariant:
          ios ? DynamicSchemeVariant.fidelity : DynamicSchemeVariant.vibrant,
    );
    if (ios) scheme = _iosSurfaces(scheme, dark);

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      platform: platform,
    );
    final text = base.textTheme;

    final buttonShape = WidgetStateProperty.resolveWith<OutlinedBorder>((states) {
      // m3 Expressive: round buttons morph toward a square when pressed
      if (!ios && states.contains(WidgetState.pressed)) {
        return RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
      }
      return const StadiumBorder();
    });
    final buttonText = WidgetStatePropertyAll(
      text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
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
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.secondary : scheme.onSurfaceVariant,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.secondaryContainer,
        indicatorShape: const StadiumBorder(),
        selectedLabelTextStyle: text.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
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
        shape: ios
            ? const StadiumBorder()
            : RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.6),
        space: 1,
      ),
    );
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
