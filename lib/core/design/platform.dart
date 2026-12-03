import 'package:flutter/material.dart';

/// which design language to render, [auto] follows the device (Android →
/// Material 3 Expressive, iOS → Liquid Glass style) and [material] /
/// [cupertino] force one look, handy for demos from Profile → Design
/// preview
enum PlatformStyle { auto, material, cupertino }

extension PlatformStyleResolve on PlatformStyle {
  TargetPlatform resolve(TargetPlatform device) => switch (this) {
        PlatformStyle.auto => device,
        PlatformStyle.material => TargetPlatform.android,
        PlatformStyle.cupertino => TargetPlatform.iOS,
      };
}

extension PlatformContext on BuildContext {
  /// true when the iOS (Liquid Glass) design should be used, reads
  /// [ThemeData.platform] so it follows the Design preview setting
  bool get isCupertino {
    final platform = Theme.of(this).platform;
    return platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
  }
}
