/// what the step source is doing right now (shown on the Today screen)
enum StepTrackingStatus {
  idle,
  starting,
  tracking,
  permissionDenied,
  unavailable,
}

/// where steps come from, the app only listens to [stepDeltas].
/// [SimulatedStepSource] is fake steps for web, desktop, emulators and
/// demos, [PedometerStepSource] is the phone's hardware step counter, and
/// `lib/bootstrap.dart` picks one at startup
abstract class StepSource {
  /// emits new steps since the last event (e.g. 12 means "12 more steps")
  Stream<int> get stepDeltas;

  Stream<StepTrackingStatus> get statusChanges;

  StepTrackingStatus get status;

  /// true for fake steps (shows Start/Stop walk controls)
  bool get isSimulated;

  bool get isRunning;

  Future<void> start();

  void stop();

  void dispose();
}
