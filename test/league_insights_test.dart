import 'package:flutter_test/flutter_test.dart';
import 'package:walkquest/data/models/league.dart';
import 'package:walkquest/services/insights/league_insights.dart';

void main() {
  const members = [
    LeagueMember(name: 'A', weekSteps: 50000, lastWeekSteps: 45000, activeDays: 7),
    LeagueMember(name: 'B', weekSteps: 20000, lastWeekSteps: 8000, activeDays: 3),
    LeagueMember(name: 'C', weekSteps: 0, lastWeekSteps: 7000),
    LeagueMember(name: 'D', weekSteps: 0),
  ];

  final insights = LeagueInsights.compute(
    members: members,
    pastWeeklyTeamSteps: const [40000, 52000],
    seatLimit: 25,
  );

  test('groups members by how often they walked', () {
    expect(insights.regularMembers, 1);
    expect(insights.occasionalMembers, 1);
    expect(insights.inactiveMembers, 2);
    expect(insights.participationRate, 0.5);
  });

  test('team totals, average and week-over-week change', () {
    expect(insights.teamStepsThisWeek, 70000);
    expect(insights.teamStepsLastWeek, 60000);
    expect(insights.avgDailyStepsPerMember, 2500); // 70,000 / 4 / 7
    expect(insights.weekOverWeekChange, closeTo(0.1667, 0.001));
    expect(insights.weeklyTeamSteps, [40000, 52000, 60000, 70000]);
  });

  test('most improved is the biggest gain, not the most steps', () {
    expect(insights.mostImproved?.name, 'B');
    expect(insights.mostImprovedGain, 12000);
  });

  test('empty league does not divide by zero', () {
    final empty = LeagueInsights.compute(members: const []);
    expect(empty.participationRate, 0);
    expect(empty.avgDailyStepsPerMember, 0);
    expect(empty.weekOverWeekChange, isNull);
    expect(empty.mostImproved, isNull);
  });

  test('weekly report mentions the key numbers', () {
    final report = insights.weeklyReport(leagueName: 'Test League', organization: 'Test Co.');
    expect(report, contains('Participation: 50%'));
    expect(report, contains('70,000'));
    expect(report, contains('+17% vs last week'));
    expect(report, contains('Most improved: B'));
  });
}
