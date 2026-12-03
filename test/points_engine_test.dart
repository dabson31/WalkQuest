import 'package:flutter_test/flutter_test.dart';
import 'package:walkquest/services/points/points_engine.dart';

void main() {
  const engine = PointsEngine();

  group('basePoints', () {
    test('gives 1 point per 100 steps, rounded down', () {
      expect(engine.basePoints(0), 0);
      expect(engine.basePoints(99), 0);
      expect(engine.basePoints(100), 1);
      expect(engine.basePoints(6250), 62);
    });
  });

  group('bonusPoints', () {
    test('no bonus below the goal', () {
      expect(
        engine.bonusPoints(steps: 5999, dailyGoal: 6000, streakBeforeToday: 4),
        0,
      );
    });

    test('goal bonus plus streak bonus', () {
      expect(
        engine.bonusPoints(steps: 6000, dailyGoal: 6000, streakBeforeToday: 3),
        50 + 30,
      );
    });

    test('streak bonus is capped', () {
      expect(
        engine.bonusPoints(steps: 9000, dailyGoal: 6000, streakBeforeToday: 30),
        50 + 50,
      );
    });
  });

  test('pointsForDay adds base and bonus', () {
    expect(
      engine.pointsForDay(steps: 7000, dailyGoal: 6000, streakBeforeToday: 1),
      70 + 50 + 10,
    );
  });
}
