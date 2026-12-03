import '../models/league.dart';
import '../models/reward.dart';
import '../models/step_day.dart';
import '../models/tournament.dart';
import '../models/user_profile.dart';

/// the only thing the app knows about storage. the MVP uses
/// [InMemoryRepository], to add a real backend (Firebase, Supabase, a
/// Go/REST API...) write another class that implements this interface and
/// pass it to `AppState` in `bootstrap.dart`, no screen changes needed
abstract class WalkQuestRepository {
  // user
  UserProfile get user;
  void saveUser(UserProfile user);

  // steps
  List<StepDay> stepHistory();
  void saveStepDay(StepDay day);

  // tournaments
  List<Tournament> tournaments();
  void saveTournament(Tournament tournament);

  // leagues
  List<League> myLeagues();
  void saveLeague(League league);
  League? findLeagueByInviteCode(String code);

  // rewards
  List<Reward> rewards();
  List<Redemption> redemptions();
  void addRedemption(Redemption redemption);
}
