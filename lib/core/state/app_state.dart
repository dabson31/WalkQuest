import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeMode;

import '../../data/models/leaderboard_entry.dart';
import '../../data/models/league.dart';
import '../../data/models/reward.dart';
import '../../data/models/step_day.dart';
import '../../data/models/tournament.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/walkquest_repository.dart';
import '../../services/insights/league_insights.dart';
import '../../services/points/points_engine.dart';
import '../../services/step_tracking/step_source.dart';
import '../design/platform.dart';
import '../theme/app_palette.dart';
import '../utils/dates.dart';
import 'app_settings.dart';

/// the app's single controller. screens read from it and call its methods,
/// it applies the business rules (points, limits) and saves through the
/// repository, and when something changes it calls [notifyListeners] so the
/// UI rebuilds
class AppState extends ChangeNotifier {
  AppState({
    required WalkQuestRepository repository,
    required StepSource stepSource,
    PointsEngine pointsEngine = const PointsEngine(),
    DateTime Function()? clock,
  })  : _repo = repository,
        _steps = stepSource,
        _engine = pointsEngine,
        _clock = clock ?? DateTime.now;

  final WalkQuestRepository _repo;
  final StepSource _steps;
  final PointsEngine _engine;
  final DateTime Function() _clock;
  final Random _random = Random();
  StreamSubscription<int>? _stepSubscription;
  StreamSubscription<StepTrackingStatus>? _statusSubscription;

  /// starts listening to the step source, safe to call more than once. a
  /// real sensor starts right away, simulated steps wait for "Start walk"
  void init() {
    if (_stepSubscription != null) return;
    _stepSubscription = _steps.stepDeltas.listen(addSteps);
    _statusSubscription =
        _steps.statusChanges.listen((_) => notifyListeners());
    if (!_steps.isSimulated) _steps.start();
  }

  // ---------------------------------------------------------------------------
  // appearance
  // ---------------------------------------------------------------------------

  /// kept separate from the rest of the state so the theme only rebuilds
  /// when appearance changes and not on every single step
  final ValueNotifier<AppSettings> settings = ValueNotifier(const AppSettings());

  void setPlatformStyle(PlatformStyle style) =>
      settings.value = settings.value.copyWith(style: style);

  void setThemeMode(ThemeMode mode) =>
      settings.value = settings.value.copyWith(themeMode: mode);

  void setPalette(AppPalette palette) =>
      settings.value = settings.value.copyWith(palette: palette);

  @override
  void dispose() {
    settings.dispose();
    _stepSubscription?.cancel();
    _statusSubscription?.cancel();
    _steps.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // user & today
  // ---------------------------------------------------------------------------

  UserProfile get user => _repo.user;
  PointsEngine get pointsEngine => _engine;
  DateTime get today => dateOnly(_clock());

  int stepsOn(DateTime day) {
    final d = dateOnly(day);
    for (final s in _repo.stepHistory()) {
      if (s.date == d) return s.steps;
    }
    return 0;
  }

  int get todaySteps => stepsOn(today);
  bool get goalMetToday => todaySteps >= user.dailyGoal;
  double get goalProgress =>
      user.dailyGoal == 0 ? 0 : (todaySteps / user.dailyGoal).clamp(0.0, 1.0);

  /// consecutive days before today where the goal was met, worked out
  /// from step history so it rolls over at midnight by itself
  int get streakBeforeToday {
    var streak = 0;
    var day = addDays(today, -1);
    while (streak < 366 && stepsOn(day) >= user.dailyGoal) {
      streak++;
      day = addDays(day, -1);
    }
    return streak;
  }

  int get currentStreak => streakBeforeToday + (goalMetToday ? 1 : 0);

  int get todayPoints => _engine.pointsForDay(
        steps: todaySteps,
        dailyGoal: user.dailyGoal,
        streakBeforeToday: streakBeforeToday,
      );

  /// the last [count] days, oldest first, with 0 for missing days
  List<StepDay> lastDays(int count) => List.generate(count, (i) {
        final day = addDays(today, i - (count - 1));
        return StepDay(date: day, steps: stepsOn(day));
      });

  int get weekSteps => lastDays(7).fold(0, (sum, d) => sum + d.steps);

  /// sum of steps on days in [start, endExclusive)
  int stepsBetween(DateTime start, DateTime endExclusive) {
    final from = dateOnly(start);
    return _repo
        .stepHistory()
        .where((d) => !d.date.isBefore(from) && d.date.isBefore(endExclusive))
        .fold(0, (sum, d) => sum + d.steps);
  }

  // ---------------------------------------------------------------------------
  // step tracking
  // ---------------------------------------------------------------------------

  /// true when steps are fake (web, desktop, demo mode)
  bool get usesSimulatedSteps => _steps.isSimulated;
  StepTrackingStatus get trackingStatus => _steps.status;
  bool get isWalking => _steps.isRunning;

  /// asks for permission / reconnects to the sensor again
  Future<void> retryTracking() => _steps.start();

  void toggleWalk() {
    if (isWalking) {
      _steps.stop();
    } else {
      _steps.start();
    }
    notifyListeners();
  }

  /// adds steps to today and awards any points earned by them
  void addSteps(int delta) {
    if (delta <= 0) return;
    final pointsBefore = todayPoints;
    _repo.saveStepDay(StepDay(date: today, steps: todaySteps + delta));
    _applyPoints(todayPoints - pointsBefore);
    notifyListeners();
  }

  void setDailyGoal(int goal) {
    final pointsBefore = todayPoints;
    user.dailyGoal = goal;
    _repo.saveUser(user);
    _applyPoints(todayPoints - pointsBefore);
    notifyListeners();
  }

  void _applyPoints(int delta) {
    if (delta == 0) return;
    user.pointsBalance = max(0, user.pointsBalance + delta);
    user.lifetimePoints = max(0, user.lifetimePoints + delta);
    _repo.saveUser(user);
  }

  // ---------------------------------------------------------------------------
  // tournaments (public)
  // ---------------------------------------------------------------------------

  List<Tournament> get tournaments => _repo.tournaments();

  Tournament? get monthlyTournament {
    for (final t in tournaments) {
      if (t.type == TournamentType.publicMonthly) return t;
    }
    return null;
  }

  List<Tournament> get sponsoredTournaments =>
      tournaments.where((t) => t.type == TournamentType.sponsored).toList();

  Tournament tournamentById(String id) =>
      tournaments.firstWhere((t) => t.id == id);

  void joinTournament(Tournament t) {
    if (t.joined) return;
    t.joinedAt = today;
    _repo.saveTournament(t);
    notifyListeners();
  }

  /// steps that count for the user: from joining (or start) until the end
  int tournamentSteps(Tournament t) {
    final joinedAt = t.joinedAt;
    if (joinedAt == null) return 0;
    final from = joinedAt.isAfter(t.startDate) ? joinedAt : t.startDate;
    return stepsBetween(from, t.endDate);
  }

  List<LeaderboardEntry> tournamentLeaderboard(Tournament t) => _ranked([
        ...t.competitors,
        if (t.joined)
          LeaderboardEntry(
            name: user.name,
            steps: tournamentSteps(t),
            isCurrentUser: true,
          ),
      ]);

  int? tournamentRank(Tournament t) => _rankOfUser(tournamentLeaderboard(t));

  // ---------------------------------------------------------------------------
  // leagues (companies)
  // ---------------------------------------------------------------------------

  List<League> get leagues => _repo.myLeagues();

  League leagueById(String id) => leagues.firstWhere((l) => l.id == id);

  /// returns an error message, or null on success
  String? joinLeague(String code) {
    if (code.trim().isEmpty) return 'Enter an invite code.';
    final league = _repo.findLeagueByInviteCode(code);
    if (league == null) return 'No league found for that code.';
    if (leagues.any((l) => l.id == league.id)) {
      return 'You are already in ${league.name}.';
    }
    final limit = league.tier.maxMembers;
    if (limit != null && league.memberCount >= limit) {
      return 'This league is full.';
    }
    _repo.saveLeague(league);
    notifyListeners();
    return null;
  }

  /// a company buys a tier and becomes the admin of a new league, payment
  /// is mocked in the MVP
  League hostLeague({
    required String organization,
    required String name,
    required LeagueTier tier,
  }) {
    final league = League(
      id: 'league-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      organization: organization.trim(),
      tier: tier,
      inviteCode: _generateInviteCode(organization),
      members: const [],
      challenges: [],
      isAdmin: true,
    );
    _repo.saveLeague(league);
    notifyListeners();
    return league;
  }

  List<Challenge> activeChallenges(League league) =>
      league.challenges.where((c) => c.endDate.isAfter(today)).toList();

  bool canAddChallenge(League league) =>
      league.isAdmin &&
      activeChallenges(league).length < league.tier.maxActiveChallenges;

  /// returns an error message, or null on success
  String? addChallenge(
    League league, {
    required String title,
    required int targetSteps,
    required int durationDays,
    required String reward,
  }) {
    if (!league.isAdmin) return 'Only the league admin can add challenges.';
    if (!canAddChallenge(league)) {
      return 'Your ${league.tier.label} plan allows '
          '${league.tier.maxActiveChallenges} active challenge(s). '
          'Upgrade to add more.';
    }
    if (title.trim().isEmpty) return 'Give the challenge a name.';
    if (targetSteps <= 0) return 'Target steps must be more than 0.';

    league.challenges.add(Challenge(
      id: 'c-${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      targetSteps: targetSteps,
      startDate: today,
      endDate: addDays(today, durationDays),
      reward: reward.trim().isEmpty ? 'Bragging rights' : reward.trim(),
    ));
    _repo.saveLeague(league);
    notifyListeners();
    return null;
  }

  int challengeSteps(Challenge c) => stepsBetween(c.startDate, c.endDate);

  /// the current user as a league member, from their real step history
  LeagueMember get _meAsMember => LeagueMember(
        name: user.name,
        weekSteps: weekSteps,
        lastWeekSteps: stepsBetween(addDays(today, -13), addDays(today, -6)),
        activeDays: lastDays(7).where((d) => d.steps > 0).length,
      );

  /// league board uses "this week" (last 7 days)
  List<LeaderboardEntry> leagueLeaderboard(League league) => _ranked([
        for (final m in league.members)
          LeaderboardEntry(name: m.name, steps: m.weekSteps),
        LeaderboardEntry(name: user.name, steps: weekSteps, isCurrentUser: true),
      ]);

  /// company dashboard numbers for a league (admins only in the UI)
  LeagueInsights leagueInsights(League league) => LeagueInsights.compute(
        members: [...league.members, _meAsMember],
        pastWeeklyTeamSteps: league.pastWeeklyTeamSteps,
        seatLimit: league.tier.maxMembers,
      );

  // ---------------------------------------------------------------------------
  // rewards
  // ---------------------------------------------------------------------------

  List<Reward> get rewards => _repo.rewards();
  List<Redemption> get redemptions => _repo.redemptions();

  bool canAfford(Reward r) => user.pointsBalance >= r.cost;

  /// spends points and returns the redemption, or null if not enough points
  Redemption? redeem(Reward reward) {
    if (!canAfford(reward)) return null;
    user.pointsBalance -= reward.cost;
    _repo.saveUser(user);
    final redemption = Redemption(
      reward: reward,
      code: 'WQ-${_randomCode(4)}-${_randomCode(4)}',
      redeemedAt: _clock(),
    );
    _repo.addRedemption(redemption);
    notifyListeners();
    return redemption;
  }

  // ---------------------------------------------------------------------------
  // helpers
  // ---------------------------------------------------------------------------

  List<LeaderboardEntry> _ranked(List<LeaderboardEntry> entries) =>
      entries..sort((a, b) => b.steps.compareTo(a.steps));

  int? _rankOfUser(List<LeaderboardEntry> ranked) {
    final index = ranked.indexWhere((e) => e.isCurrentUser);
    return index == -1 ? null : index + 1;
  }

  String _generateInviteCode(String organization) {
    final letters = organization.toUpperCase().replaceAll(RegExp('[^A-Z]'), '');
    final prefix = letters.isEmpty
        ? 'WALK'
        : letters.substring(0, min(5, letters.length));
    return '$prefix-${_randomCode(4)}';
  }

  String _randomCode(int length) {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    return List.generate(length, (_) => chars[_random.nextInt(chars.length)])
        .join();
  }
}
