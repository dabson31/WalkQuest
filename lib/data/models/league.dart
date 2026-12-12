
/// the plans a company can buy to host a private league, priced in
/// Bahraini dinars, prices are still to be validated with real companies
enum LeagueTier { starter, business, enterprise }

extension LeagueTierInfo on LeagueTier {
  String get label => switch (this) {
        LeagueTier.starter => 'Starter',
        LeagueTier.business => 'Business',
        LeagueTier.enterprise => 'Enterprise',
      };

  String get price => switch (this) {
        LeagueTier.starter => 'BD 18 / month',
        LeagueTier.business => 'BD 75 / month',
        LeagueTier.enterprise => 'Custom pricing',
      };

  /// null means unlimited
  int? get maxMembers => switch (this) {
        LeagueTier.starter => 25,
        LeagueTier.business => 250,
        LeagueTier.enterprise => null,
      };

  int get maxActiveChallenges => switch (this) {
        LeagueTier.starter => 1,
        LeagueTier.business => 5,
        LeagueTier.enterprise => 20,
      };

  List<String> get features => switch (this) {
        LeagueTier.starter => [
            'Up to 25 employees',
            '1 active challenge',
            'Weekly leaderboard',
          ],
        LeagueTier.business => [
            'Up to 250 employees',
            '5 active challenges',
            'Custom company rewards',
          ],
        LeagueTier.enterprise => [
            'Unlimited employees',
            '20 active challenges',
            'Brand-sponsored prizes and reporting',
          ],
      };
}

/// a step goal inside a league, set by the league admin
class Challenge {
  const Challenge({
    required this.id,
    required this.title,
    required this.targetSteps,
    required this.startDate,
    required this.endDate,
    required this.reward,
  });

  final String id;
  final String title;
  final int targetSteps;
  final DateTime startDate;
  final DateTime endDate; // exclusive
  final String reward;
}

/// one member of a league with this week's and last week's activity, the
/// current user gets added on the fly from their real step history
class LeagueMember {
  const LeagueMember({
    required this.name,
    required this.weekSteps,
    this.lastWeekSteps = 0,
    this.activeDays = 0,
  });

  final String name;

  /// steps in the last 7 days
  final int weekSteps;

  /// steps in the 7 days before that
  final int lastWeekSteps;

  /// days with any steps in the last 7 days (0–7)
  final int activeDays;
}

/// a private, invite-only group, usually one company's employees
class League {
  League({
    required this.id,
    required this.name,
    required this.organization,
    required this.tier,
    required this.inviteCode,
    required this.members,
    required this.challenges,
    required this.isAdmin,
    this.pastWeeklyTeamSteps = const [],
  });

  final String id;
  final String name;
  final String organization;
  final LeagueTier tier;
  final String inviteCode;

  /// other members (the current user is added on the fly)
  final List<LeagueMember> members;
  final List<Challenge> challenges;

  /// true if the current user hosts (owns) this league
  final bool isAdmin;

  /// whole team step totals for earlier weeks, oldest first, not counting
  /// last week and this week since those get computed from [members]
  final List<int> pastWeeklyTeamSteps;

  int get memberCount => members.length + 1;
}
