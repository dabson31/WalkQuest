import '../../core/utils/dates.dart';
import '../models/league.dart';
import '../models/reward.dart';
import '../models/step_day.dart';
import '../models/tournament.dart';
import '../models/user_profile.dart';
import '../seed/seed_data.dart';
import 'walkquest_repository.dart';

/// keeps everything in memory, data resets when the app restarts
class InMemoryRepository implements WalkQuestRepository {
  InMemoryRepository(SeedData seed)
      : _user = seed.user,
        _steps = {for (final d in seed.stepHistory) dateOnly(d.date): d},
        _tournaments = [...seed.tournaments],
        _leagues = [...seed.myLeagues],
        _joinableLeagues = [...seed.joinableLeagues],
        _rewards = [...seed.rewards];

  /// convenience constructor with demo data relative to [now]
  factory InMemoryRepository.seeded({DateTime? now}) =>
      InMemoryRepository(SeedData.build(now ?? DateTime.now()));

  UserProfile _user;
  final Map<DateTime, StepDay> _steps;
  final List<Tournament> _tournaments;
  final List<League> _leagues;
  final List<League> _joinableLeagues;
  final List<Reward> _rewards;
  final List<Redemption> _redemptions = [];

  @override
  UserProfile get user => _user;

  @override
  void saveUser(UserProfile user) => _user = user;

  @override
  List<StepDay> stepHistory() =>
      _steps.values.toList()..sort((a, b) => a.date.compareTo(b.date));

  @override
  void saveStepDay(StepDay day) => _steps[dateOnly(day.date)] = day;

  @override
  List<Tournament> tournaments() => List.unmodifiable(_tournaments);

  @override
  void saveTournament(Tournament tournament) =>
      _replaceOrAdd(_tournaments, tournament, (t) => t.id == tournament.id);

  @override
  List<League> myLeagues() => List.unmodifiable(_leagues);

  @override
  void saveLeague(League league) {
    _replaceOrAdd(_leagues, league, (l) => l.id == league.id);
    _joinableLeagues.removeWhere((l) => l.id == league.id);
  }

  @override
  League? findLeagueByInviteCode(String code) {
    final normalized = code.trim().toUpperCase();
    for (final league in [..._joinableLeagues, ..._leagues]) {
      if (league.inviteCode == normalized) return league;
    }
    return null;
  }

  @override
  List<Reward> rewards() => List.unmodifiable(_rewards);

  @override
  List<Redemption> redemptions() => List.unmodifiable(_redemptions.reversed);

  @override
  void addRedemption(Redemption redemption) => _redemptions.add(redemption);

  void _replaceOrAdd<T>(List<T> list, T item, bool Function(T) match) {
    final index = list.indexWhere(match);
    if (index == -1) {
      list.add(item);
    } else {
      list[index] = item;
    }
  }
}
