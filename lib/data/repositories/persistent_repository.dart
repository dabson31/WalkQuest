import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/league.dart';
import '../models/reward.dart';
import '../models/step_day.dart';
import '../models/tournament.dart';
import '../models/user_profile.dart';
import 'walkquest_repository.dart';

/// wraps another repository and saves the user's own data on the phone
/// (shared_preferences) so it survives app restarts, that's step history
/// (last 90 days), the profile (name, daily goal, points) and redeemed
/// rewards with their codes. tournaments and leagues still come from demo
/// data in the MVP, it's a decorator so anything not listed above just
/// passes straight through to [_inner]
class PersistentRepository implements WalkQuestRepository {
  PersistentRepository(this._inner, this._prefs) {
    _restore();
  }

  static const _userKey = 'wq.user';
  static const _stepsKey = 'wq.steps';
  static const _redemptionsKey = 'wq.redemptions';
  static const _daysKept = 90;

  final WalkQuestRepository _inner;
  final SharedPreferences _prefs;

  // ---------------------------------------------------------------------------
  // saved data
  // ---------------------------------------------------------------------------

  @override
  UserProfile get user => _inner.user;

  @override
  void saveUser(UserProfile user) {
    _inner.saveUser(user);
    _prefs.setString(
      _userKey,
      jsonEncode({
        'name': user.name,
        'dailyGoal': user.dailyGoal,
        'pointsBalance': user.pointsBalance,
        'lifetimePoints': user.lifetimePoints,
      }),
    );
  }

  @override
  List<StepDay> stepHistory() => _inner.stepHistory();

  @override
  void saveStepDay(StepDay day) {
    _inner.saveStepDay(day);
    final recent = _inner.stepHistory().reversed.take(_daysKept);
    _prefs.setString(
      _stepsKey,
      jsonEncode({for (final d in recent) _dateKey(d.date): d.steps}),
    );
  }

  @override
  List<Redemption> redemptions() => _inner.redemptions();

  @override
  void addRedemption(Redemption redemption) {
    _inner.addRedemption(redemption);
    _prefs.setString(
      _redemptionsKey,
      jsonEncode([
        for (final r in _inner.redemptions().reversed)
          {
            'rewardId': r.reward.id,
            'code': r.code,
            'redeemedAt': r.redeemedAt.toIso8601String(),
          },
      ]),
    );
  }

  // ---------------------------------------------------------------------------
  // passed through (demo data in the MVP)
  // ---------------------------------------------------------------------------

  @override
  List<Tournament> tournaments() => _inner.tournaments();

  @override
  void saveTournament(Tournament tournament) =>
      _inner.saveTournament(tournament);

  @override
  List<League> myLeagues() => _inner.myLeagues();

  @override
  void saveLeague(League league) => _inner.saveLeague(league);

  @override
  League? findLeagueByInviteCode(String code) =>
      _inner.findLeagueByInviteCode(code);

  @override
  List<Reward> rewards() => _inner.rewards();

  // ---------------------------------------------------------------------------
  // loading
  // ---------------------------------------------------------------------------

  /// copies saved data into the inner repository, corrupt data gets
  /// ignored instead of crashing the app
  void _restore() {
    try {
      final userJson = _prefs.getString(_userKey);
      if (userJson != null) {
        final map = jsonDecode(userJson) as Map<String, dynamic>;
        final user = _inner.user
          ..name = map['name'] as String
          ..dailyGoal = map['dailyGoal'] as int
          ..pointsBalance = map['pointsBalance'] as int
          ..lifetimePoints = map['lifetimePoints'] as int;
        _inner.saveUser(user);
      }

      final stepsJson = _prefs.getString(_stepsKey);
      if (stepsJson != null) {
        final map = jsonDecode(stepsJson) as Map<String, dynamic>;
        map.forEach((date, steps) {
          _inner.saveStepDay(
            StepDay(date: DateTime.parse(date), steps: steps as int),
          );
        });
      }

      final redemptionsJson = _prefs.getString(_redemptionsKey);
      if (redemptionsJson != null) {
        final rewardsById = {for (final r in _inner.rewards()) r.id: r};
        for (final item in jsonDecode(redemptionsJson) as List<dynamic>) {
          final map = item as Map<String, dynamic>;
          final reward = rewardsById[map['rewardId']];
          if (reward == null) continue;
          _inner.addRedemption(Redemption(
            reward: reward,
            code: map['code'] as String,
            redeemedAt: DateTime.parse(map['redeemedAt'] as String),
          ));
        }
      }
    } on Object catch (e) {
      debugPrint('WalkQuest: could not restore saved data: $e');
    }
  }

  static String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
