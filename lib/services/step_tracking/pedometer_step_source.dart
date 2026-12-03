import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:pedometer/pedometer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'activity_permission.dart';
import 'step_delta.dart';
import 'step_source.dart';

/// real steps from the phone's hardware step counter (package `pedometer`),
/// Android TYPE_STEP_COUNTER and iOS CoreMotion. the sensor reports a
/// running total since boot so we save the last total we saw, that way
/// steps walked while the app was closed still get credited when it opens
/// again and a reboot doesn't lose or double count anything (see
/// [stepDelta])
class PedometerStepSource implements StepSource {
  PedometerStepSource(this._prefs);

  static const _lastTotalKey = 'wq.pedometer.lastTotal';

  final SharedPreferences _prefs;
  final StreamController<int> _deltas = StreamController<int>.broadcast();
  final StreamController<StepTrackingStatus> _statuses =
      StreamController<StepTrackingStatus>.broadcast();
  StreamSubscription<StepCount>? _subscription;
  StepTrackingStatus _status = StepTrackingStatus.idle;
  int _permissionAttempts = 0;

  @override
  Stream<int> get stepDeltas => _deltas.stream;

  @override
  Stream<StepTrackingStatus> get statusChanges => _statuses.stream;

  @override
  StepTrackingStatus get status => _status;

  @override
  bool get isSimulated => false;

  @override
  bool get isRunning => _subscription != null;

  @override
  Future<void> start() async {
    if (_subscription != null) return;
    _setStatus(StepTrackingStatus.starting);

    if (!await _ensurePermission()) {
      _setStatus(StepTrackingStatus.permissionDenied);
      return;
    }
    if (_deltas.isClosed || _subscription != null) return;

    _subscription = Pedometer.stepCountStream.listen(
      _onStepCount,
      onError: (Object _) => _setStatus(StepTrackingStatus.unavailable),
    );
  }

  /// Android 10+ needs the "Physical activity" runtime permission, iOS
  /// shows its own Motion & Fitness prompt the first time the sensor is
  /// used so nothing to request there
  Future<bool> _ensurePermission() async {
    if (defaultTargetPlatform != TargetPlatform.android) return true;
    _permissionAttempts++;
    try {
      final result = await ActivityPermission.request();
      if (result == ActivityPermissionStatus.granted) return true;
      // "don't ask again", the dialog can't be shown anymore so when
      // the user taps Allow (not on the automatic attempt at launch)
      // we open Settings
      if (result == ActivityPermissionStatus.permanentlyDenied &&
          _permissionAttempts > 1) {
        await ActivityPermission.openSettings();
      }
      return false;
    } on PlatformException {
      return false;
    }
  }

  void _onStepCount(StepCount event) {
    _setStatus(StepTrackingStatus.tracking);
    final previous = _prefs.getInt(_lastTotalKey);
    _prefs.setInt(_lastTotalKey, event.steps);

    final delta = stepDelta(previousTotal: previous, currentTotal: event.steps);
    if (delta > 0 && !_deltas.isClosed) _deltas.add(delta);
  }

  void _setStatus(StepTrackingStatus status) {
    if (_status == status || _statuses.isClosed) return;
    _status = status;
    _statuses.add(status);
  }

  @override
  void stop() {
    _subscription?.cancel();
    _subscription = null;
    _setStatus(StepTrackingStatus.idle);
  }

  @override
  void dispose() {
    stop();
    _deltas.close();
    _statuses.close();
  }
}
