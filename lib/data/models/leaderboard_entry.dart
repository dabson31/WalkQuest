/// one row on any leaderboard (tournament or league)
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.name,
    required this.steps,
    this.isCurrentUser = false,
  });

  final String name;
  final int steps;
  final bool isCurrentUser;
}
