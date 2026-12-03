import 'dart:async';
import 'dart:math';

import 'step_source.dart';

/// fakes a walk, emits a burst of steps every second while running, sped up
/// (~20 steps/second) so a demo shows progress fast
class SimulatedStepSource implements StepSource {
  SimulatedStepSource({
    this.interval = const Duration(seconds: 1),
    Random? random,
  }) : _random = random ?? Random();

  final Duration interval;
  final Random _random;
  final StreamController<int> _deltas = StreamController<int>.broadcast();
  final StreamController<StepTrackingStatus> _statuses =
      StreamController<StepTrackingStatus>.broadcast();
  Timer? _timer;

  @override
  Stream<int> get stepDeltas => _deltas.stream;

  @override
  Stream<StepTrackingStatus> get statusChanges => _statuses.stream;

  @override
  StepTrackingStatus get status =>
      isRunning ? StepTrackingStatus.tracking : StepTrackingStatus.idle;

  @override
  bool get isSimulated => true;

  @override
  bool get isRunning => _timer != null;

  @override
  Future<void> start() async {
    if (isRunning) return;
    _timer = Timer.periodic(interval, (_) {
      _deltas.add(15 + _random.nextInt(10));
    });
    _statuses.add(status);
  }

  @override
  void stop() {
    _timer?.cancel();
    _timer = null;
    if (!_statuses.isClosed) _statuses.add(status);
  }

  @override
  void dispose() {
    stop();
    _deltas.close();
    _statuses.close();
  }
}
