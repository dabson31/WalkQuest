import 'package:flutter_test/flutter_test.dart';
import 'package:walkquest/core/state/app_state.dart';
import 'package:walkquest/data/models/league.dart';
import 'package:walkquest/data/repositories/in_memory_repository.dart';
import 'package:walkquest/services/step_tracking/simulated_step_source.dart';

void main() {
  final now = DateTime(2026, 12, 2, 10);

  AppState buildState() => AppState(
        repository: InMemoryRepository.seeded(now: now),
        stepSource: SimulatedStepSource(),
        clock: () => now,
      );

  test('adding steps awards points', () {
    final app = buildState();
    final before = app.user.pointsBalance;
    app.addSteps(1000); // 2,340 -> 3,340 steps: +10 base points
    expect(app.todaySteps, 3340);
    expect(app.user.pointsBalance, before + 10);
  });

  test('hitting the daily goal adds the bonus and extends the streak', () {
    final app = buildState();
    final streak = app.currentStreak;
    final before = app.user.pointsBalance;
    app.addSteps(app.user.dailyGoal - app.todaySteps); // exactly the goal
    expect(app.goalMetToday, isTrue);
    expect(app.currentStreak, streak + 1);
    // demo history has a 2-day streak (yesterday 7,400 and 6,300 before it)
    expect(app.streakBeforeToday, 2);
    // 2,340 -> 6,000 steps = +37 base, +50 goal, +20 streak
    expect(app.user.pointsBalance, before + 37 + 50 + 20);
  });

  test('redeeming spends points and fails when too expensive', () {
    final app = buildState();
    final cheap = app.rewards.firstWhere((r) => r.cost <= app.user.pointsBalance);
    final balance = app.user.pointsBalance;
    expect(app.redeem(cheap), isNotNull);
    expect(app.user.pointsBalance, balance - cheap.cost);

    final pricey = app.rewards.reduce((a, b) => a.cost > b.cost ? a : b);
    expect(app.redeem(pricey), isNull);
  });

  test('joining a league with a code', () {
    final app = buildState();
    expect(app.joinLeague('nope'), isNotNull);
    expect(app.joinLeague('acme-2026'), isNull);
    expect(app.leagues.any((l) => l.inviteCode == 'ACME-2026'), isTrue);
  });

  test('hosted league respects the tier challenge limit', () {
    final app = buildState();
    final league = app.hostLeague(
      organization: 'Test Org',
      name: 'Test League',
      tier: LeagueTier.starter, // 1 active challenge
    );
    expect(league.isAdmin, isTrue);
    expect(
      app.addChallenge(league,
          title: 'One', targetSteps: 1000, durationDays: 7, reward: ''),
      isNull,
    );
    expect(
      app.addChallenge(league,
          title: 'Two', targetSteps: 1000, durationDays: 7, reward: ''),
      isNotNull,
    );
  });
}
