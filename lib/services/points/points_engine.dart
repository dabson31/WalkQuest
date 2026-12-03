/// all reward rules in one place, pure Dart, no Flutter, easy to unit test.
/// MVP rules: 1 point for every 100 steps, hitting the daily goal adds a 50
/// point bonus, and each day of streak before today adds 10 more (max +50)
class PointsEngine {
  const PointsEngine({
    this.stepsPerPoint = 100,
    this.goalBonus = 50,
    this.streakBonusPerDay = 10,
    this.maxStreakBonus = 50,
  });

  final int stepsPerPoint;
  final int goalBonus;
  final int streakBonusPerDay;
  final int maxStreakBonus;

  int basePoints(int steps) => steps < 0 ? 0 : steps ~/ stepsPerPoint;

  int bonusPoints({
    required int steps,
    required int dailyGoal,
    required int streakBeforeToday,
  }) {
    if (steps < dailyGoal) return 0;
    final streakBonus = streakBeforeToday * streakBonusPerDay;
    return goalBonus + (streakBonus > maxStreakBonus ? maxStreakBonus : streakBonus);
  }

  int pointsForDay({
    required int steps,
    required int dailyGoal,
    required int streakBeforeToday,
  }) =>
      basePoints(steps) +
      bonusPoints(
        steps: steps,
        dailyGoal: dailyGoal,
        streakBeforeToday: streakBeforeToday,
      );
}
