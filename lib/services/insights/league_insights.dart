import '../../core/utils/formatters.dart';
import '../../data/models/league.dart';

/// aggregated numbers a company (league admin / HR) sees on its dashboard,
/// pure Dart built from member activity with no Flutter so it's easy to
/// unit test. HR only sees team level figures, the only individual shown is
/// the "most improved" member as positive recognition
class LeagueInsights {
  const LeagueInsights({
    required this.memberCount,
    required this.regularMembers,
    required this.occasionalMembers,
    required this.inactiveMembers,
    required this.teamStepsThisWeek,
    required this.teamStepsLastWeek,
    required this.weeklyTeamSteps,
    required this.mostImproved,
    required this.seatLimit,
  });

  /// days active in a week to count as "regular"
  static const int regularDays = 5;

  final int memberCount;

  /// active on [regularDays]+ of the last 7 days
  final int regularMembers;

  /// active on 1 to [regularDays]-1 days
  final int occasionalMembers;

  /// no steps in the last 7 days
  final int inactiveMembers;

  final int teamStepsThisWeek;
  final int teamStepsLastWeek;

  /// team totals per week, oldest first; the last value is this week
  final List<int> weeklyTeamSteps;

  /// biggest increase vs last week (null if nobody improved)
  final LeagueMember? mostImproved;

  /// plan seat limit (null = unlimited)
  final int? seatLimit;

  int get activeMembers => regularMembers + occasionalMembers;

  /// share of members who walked at least once this week (0–1)
  double get participationRate =>
      memberCount == 0 ? 0 : activeMembers / memberCount;

  /// average steps per member per day over the last 7 days
  int get avgDailyStepsPerMember =>
      memberCount == 0 ? 0 : (teamStepsThisWeek / memberCount / 7).round();

  /// change in team steps vs last week (e.g. 0.08 = +8%), null if no data
  double? get weekOverWeekChange => teamStepsLastWeek == 0
      ? null
      : (teamStepsThisWeek - teamStepsLastWeek) / teamStepsLastWeek;

  int get mostImprovedGain =>
      mostImproved == null ? 0 : mostImproved!.weekSteps - mostImproved!.lastWeekSteps;

  double? get seatUsage => seatLimit == null ? null : memberCount / seatLimit!;

  factory LeagueInsights.compute({
    required List<LeagueMember> members,
    List<int> pastWeeklyTeamSteps = const [],
    int? seatLimit,
  }) {
    var regular = 0, occasional = 0, inactive = 0;
    var thisWeek = 0, lastWeek = 0;
    LeagueMember? improved;
    var bestGain = 0;

    for (final m in members) {
      if (m.activeDays >= regularDays) {
        regular++;
      } else if (m.activeDays > 0 || m.weekSteps > 0) {
        occasional++;
      } else {
        inactive++;
      }
      thisWeek += m.weekSteps;
      lastWeek += m.lastWeekSteps;
      final gain = m.weekSteps - m.lastWeekSteps;
      if (gain > bestGain) {
        bestGain = gain;
        improved = m;
      }
    }

    return LeagueInsights(
      memberCount: members.length,
      regularMembers: regular,
      occasionalMembers: occasional,
      inactiveMembers: inactive,
      teamStepsThisWeek: thisWeek,
      teamStepsLastWeek: lastWeek,
      weeklyTeamSteps: [...pastWeeklyTeamSteps, lastWeek, thisWeek],
      mostImproved: improved,
      seatLimit: seatLimit,
    );
  }

  /// plain-text summary an HR manager can paste into an email or chat
  String weeklyReport({required String leagueName, required String organization}) {
    final change = weekOverWeekChange;
    final changeText = change == null
        ? ''
        : ' (${change >= 0 ? '+' : ''}${(change * 100).round()}% vs last week)';
    final buffer = StringBuffer()
      ..writeln('WalkQuest weekly report: $leagueName ($organization)')
      ..writeln('Period: last 7 days')
      ..writeln()
      ..writeln('• Participation: ${(participationRate * 100).round()}% '
          '($activeMembers of $memberCount members walked)')
      ..writeln('• Team steps: ${formatNumber(teamStepsThisWeek)}$changeText')
      ..writeln('• Average: ${formatNumber(avgDailyStepsPerMember)} steps per member per day')
      ..writeln('• Engagement: $regularMembers regular, $occasionalMembers occasional, '
          '$inactiveMembers inactive');
    if (mostImproved != null) {
      buffer.writeln('• Most improved: ${mostImproved!.name} '
          '(+${formatNumber(mostImprovedGain)} steps)');
    }
    return buffer.toString().trimRight();
  }
}
