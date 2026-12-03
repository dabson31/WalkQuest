import 'package:flutter/services.dart';

enum ActivityPermissionStatus { granted, denied, permanentlyDenied }

/// the Android "Physical activity" permission (ACTIVITY_RECOGNITION) the
/// step counter needs on Android 10+. talks to WalkQuestActivity.kt over a
/// platform channel so no plugin needed, Android only since iOS shows its
/// own Motion & Fitness prompt automatically
class ActivityPermission {
  ActivityPermission._();

  static const MethodChannel _channel =
      MethodChannel('walkquest/activity_permission');

  static Future<ActivityPermissionStatus> status() async =>
      _parse(await _channel.invokeMethod<String>('status'));

  /// shows the system dialog if needed and returns the outcome
  static Future<ActivityPermissionStatus> request() async =>
      _parse(await _channel.invokeMethod<String>('request'));

  /// opens this app's page in system Settings (for "don't ask again")
  static Future<void> openSettings() =>
      _channel.invokeMethod<void>('openSettings');

  static ActivityPermissionStatus _parse(String? value) => switch (value) {
        'granted' => ActivityPermissionStatus.granted,
        'permanentlyDenied' => ActivityPermissionStatus.permanentlyDenied,
        _ => ActivityPermissionStatus.denied,
      };
}
