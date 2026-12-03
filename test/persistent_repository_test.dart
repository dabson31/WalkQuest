import 'package:flutter_test/flutter_test.dart';
import 'package:walkquest/data/models/reward.dart';
import 'package:walkquest/data/models/step_day.dart';
import 'package:walkquest/data/repositories/in_memory_repository.dart';
import 'package:walkquest/data/repositories/persistent_repository.dart';
import 'package:walkquest/data/seed/seed_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 12, 2, 10);

  PersistentRepository build(SharedPreferences prefs) => PersistentRepository(
        InMemoryRepository(SeedData.build(now, includeDemoSteps: false)),
        prefs,
      );

  test('steps, profile and redemptions survive a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final first = build(prefs);
    expect(first.stepHistory(), isEmpty);

    first.saveStepDay(StepDay(date: DateTime(2026, 12, 2), steps: 4321));
    first.saveUser(first.user
      ..dailyGoal = 3000
      ..pointsBalance = 999);
    final reward = first.rewards().first;
    first.addRedemption(Redemption(
      reward: reward,
      code: 'WQ-TEST-0001',
      redeemedAt: now,
    ));

    // "Restart": a brand-new repository reading the same storage
    final second = build(prefs);
    expect(second.stepHistory().single.steps, 4321);
    expect(second.user.dailyGoal, 3000);
    expect(second.user.pointsBalance, 999);
    expect(second.redemptions().single.code, 'WQ-TEST-0001');
    expect(second.redemptions().single.reward.id, reward.id);
  });
}
