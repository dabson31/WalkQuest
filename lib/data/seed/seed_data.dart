import '../../core/utils/dates.dart';
import '../models/leaderboard_entry.dart';
import '../models/league.dart';
import '../models/reward.dart';
import '../models/step_day.dart';
import '../models/tournament.dart';
import '../models/user_profile.dart';

/// demo data so the app looks alive on first launch. brand names (adidas,
/// Nike, …) are only there for illustration, WalkQuest isn't affiliated
/// with or endorsed by them and the employer companies are made up
class SeedData {
  SeedData({
    required this.user,
    required this.stepHistory,
    required this.tournaments,
    required this.myLeagues,
    required this.joinableLeagues,
    required this.rewards,
  });

  final UserProfile user;
  final List<StepDay> stepHistory;
  final List<Tournament> tournaments;
  final List<League> myLeagues;

  /// leagues the user can join with an invite code (e.g, ACME-2026)
  final List<League> joinableLeagues;
  final List<Reward> rewards;

  /// [includeDemoSteps] adds two weeks of fake walking history for demos,
  /// on a real phone it's false so the user's own steps start from zero
  factory SeedData.build(DateTime now, {bool includeDemoSteps = true}) {
    final today = dateOnly(now);
    DateTime daysAgo(int n) => addDays(today, -n);

    // last 13 days of history + a small start for today
    const pastSteps = [
      5200, 6100, 4300, 7200, 6800, 3900, 6400, //
      7100, 5600, 6900, 4800, 6300, 7400,
    ];
    final history = !includeDemoSteps
        ? <StepDay>[]
        : [
      for (var i = 0; i < pastSteps.length; i++)
        StepDay(date: daysAgo(pastSteps.length - i), steps: pastSteps[i]),
      StepDay(date: today, steps: 2340),
    ];

    final monthStart = startOfMonth(today);
    final monthEnd = startOfNextMonth(today);
    final daysIntoMonth = today.difference(monthStart).inDays + 1;
    int monthSoFar(int dailyAverage) => dailyAverage * daysIntoMonth;

    final monthly = Tournament(
      id: 'public-${today.year}-${today.month}',
      title: 'Monthly Walk Cup',
      description:
          'Free for everyone. Walk as much as you can this month — the top '
          'walkers win prizes from our partners. Resets on the 1st.',
      type: TournamentType.publicMonthly,
      sponsor: 'adidas',
      startDate: monthStart,
      endDate: monthEnd,
      prizes: const [
        Prize(place: '1st', description: 'adidas Ultraboost running shoes'),
        Prize(place: '2nd – 3rd', description: 'BD 20 adidas gift card'),
        Prize(place: 'Top 10', description: '1,000 bonus points'),
      ],
      competitors: [
        LeaderboardEntry(name: 'Sara M.', steps: monthSoFar(11200)),
        LeaderboardEntry(name: 'Omar K.', steps: monthSoFar(9800)),
        LeaderboardEntry(name: 'Lina A.', steps: monthSoFar(8700)),
        LeaderboardEntry(name: 'Yousif H.', steps: monthSoFar(7600)),
        LeaderboardEntry(name: 'Maryam S.', steps: monthSoFar(6900)),
        LeaderboardEntry(name: 'Ali R.', steps: monthSoFar(5100)),
        LeaderboardEntry(name: 'Noor B.', steps: monthSoFar(4600)),
        LeaderboardEntry(name: 'Hamad J.', steps: monthSoFar(3800)),
        LeaderboardEntry(name: 'Zainab F.', steps: monthSoFar(3100)),
        LeaderboardEntry(name: 'Khalid T.', steps: monthSoFar(2500)),
        LeaderboardEntry(name: 'Fatima D.', steps: monthSoFar(1900)),
      ],
      joinedAt: monthStart,
    );

    final sponsored = [
      Tournament(
        id: 'nike-100k',
        title: 'Nike 100K Challenge',
        description:
            'Walk 100,000 steps in two weeks. Everyone who finishes gets a '
            'Nike discount code.',
        type: TournamentType.sponsored,
        sponsor: 'Nike',
        startDate: daysAgo(2),
        endDate: addDays(today, 12),
        targetSteps: 100000,
        prizes: const [
          Prize(place: 'Everyone who finishes', description: '20% off at Nike'),
        ],
        competitors: const [
          LeaderboardEntry(name: 'Sara M.', steps: 24100),
          LeaderboardEntry(name: 'Omar K.', steps: 19800),
          LeaderboardEntry(name: 'Noor B.', steps: 12400),
        ],
      ),
      Tournament(
        id: 'decathlon-weekend',
        title: 'Decathlon Weekend Sprint',
        description:
            'Most steps over the weekend wins. Short, fun and beginner '
            'friendly.',
        type: TournamentType.sponsored,
        sponsor: 'Decathlon',
        startDate: today,
        endDate: addDays(today, 3),
        prizes: const [
          Prize(place: '1st', description: 'Decathlon Quechua hiking backpack'),
          Prize(place: 'Top 5', description: '500 bonus points'),
        ],
        competitors: const [
          LeaderboardEntry(name: 'Lina A.', steps: 3100),
          LeaderboardEntry(name: 'Yousif H.', steps: 2800),
          LeaderboardEntry(name: 'Ali R.', steps: 1500),
        ],
      ),
    ];

    final companyLeague = League(
      id: 'northwind',
      name: 'Northwind Steps League',
      organization: 'Northwind Co.',
      tier: LeagueTier.business,
      inviteCode: 'NORTH-2026',
      // the demo user hosts this league, so the company dashboard has data
      isAdmin: true,
      pastWeeklyTeamSteps: const [228000, 241000, 259000],
      members: const [
        LeagueMember(name: 'Reem (HR)', weekSteps: 52300, lastWeekSteps: 48800, activeDays: 7),
        LeagueMember(name: 'Jassim', weekSteps: 47100, lastWeekSteps: 44000, activeDays: 6),
        LeagueMember(name: 'Dana', weekSteps: 38800, lastWeekSteps: 41200, activeDays: 5),
        LeagueMember(name: 'Abbas', weekSteps: 31200, lastWeekSteps: 22500, activeDays: 5),
        LeagueMember(name: 'Huda', weekSteps: 26400, lastWeekSteps: 25000, activeDays: 4),
        LeagueMember(name: 'Faris', weekSteps: 21800, lastWeekSteps: 9800, activeDays: 4),
        LeagueMember(name: 'Mariam', weekSteps: 17500, lastWeekSteps: 19000, activeDays: 3),
        LeagueMember(name: 'Yaser', weekSteps: 12400, lastWeekSteps: 15000, activeDays: 2),
        LeagueMember(name: 'Sana', weekSteps: 8100, lastWeekSteps: 6000, activeDays: 2),
        LeagueMember(name: 'Omar', weekSteps: 0, lastWeekSteps: 3200),
        LeagueMember(name: 'Layla', weekSteps: 0),
      ],
      challenges: [
        Challenge(
          id: 'nw-1',
          title: 'Two-week team push',
          targetSteps: 70000,
          startDate: daysAgo(3),
          endDate: addDays(today, 11),
          reward: 'Extra half-day off',
        ),
      ],
    );

    final joinable = League(
      id: 'acme',
      name: 'Acme Health Walkers',
      organization: 'Acme Health',
      tier: LeagueTier.starter,
      inviteCode: 'ACME-2026',
      isAdmin: false,
      pastWeeklyTeamSteps: const [98000, 104000],
      members: const [
        LeagueMember(name: 'Mona', weekSteps: 44100, lastWeekSteps: 40100, activeDays: 7),
        LeagueMember(name: 'Faisal', weekSteps: 39000, lastWeekSteps: 41000, activeDays: 6),
        LeagueMember(name: 'Rana', weekSteps: 21500, lastWeekSteps: 18000, activeDays: 4),
      ],
      challenges: [
        Challenge(
          id: 'acme-1',
          title: 'Lunch-walk week',
          targetSteps: 35000,
          startDate: daysAgo(1),
          endDate: addDays(today, 6),
          reward: 'Team lunch',
        ),
      ],
    );

    return SeedData(
      user: UserProfile(
        id: 'me',
        name: 'Hasan',
        dailyGoal: 6000,
        pointsBalance: 1250,
        lifetimePoints: 1850,
      ),
      stepHistory: history,
      tournaments: [monthly, ...sponsored],
      myLeagues: [companyLeague],
      joinableLeagues: [joinable],
      rewards: const [
        Reward(
          id: 'r1',
          title: 'Free handcrafted drink',
          partner: 'Starbucks',
          description: 'Any tall handcrafted drink at participating stores.',
          cost: 400,
          category: RewardCategory.voucher,
        ),
        Reward(
          id: 'r2',
          title: '15% off running shoes',
          partner: 'adidas',
          description: 'One-time discount on any pair of adidas running shoes.',
          cost: 900,
          category: RewardCategory.gear,
        ),
        Reward(
          id: 'r3',
          title: 'Plant a tree',
          partner: 'One Tree Planted',
          description: 'One tree planted in your name.',
          cost: 600,
          category: RewardCategory.charity,
        ),
        Reward(
          id: 'r4',
          title: '1-week gym pass',
          partner: 'Fitness First',
          description: 'Seven days of full access at Fitness First clubs.',
          cost: 1500,
          category: RewardCategory.experience,
        ),
        Reward(
          id: 'r5',
          title: 'Wireless earbuds',
          partner: 'JBL',
          description: 'JBL sweat-resistant sport earbuds for your walks.',
          cost: 5000,
          category: RewardCategory.gear,
        ),
      ],
    );
  }
}
