import 'package:flutter_test/flutter_test.dart';
import 'package:walkquest/services/step_tracking/step_delta.dart';

void main() {
  test('first reading only sets the baseline', () {
    expect(stepDelta(previousTotal: null, currentTotal: 48210), 0);
  });

  test('counts the difference between readings', () {
    expect(stepDelta(previousTotal: 1000, currentTotal: 1037), 37);
    expect(stepDelta(previousTotal: 1000, currentTotal: 1000), 0);
  });

  test('steps walked while the app was closed are counted on reopen', () {
    expect(stepDelta(previousTotal: 5000, currentTotal: 8200), 3200);
  });

  test('after a reboot the counter restarts, so the new total is all new', () {
    expect(stepDelta(previousTotal: 90000, currentTotal: 150), 150);
  });
}
