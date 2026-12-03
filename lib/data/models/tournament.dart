import 'leaderboard_entry.dart';

enum TournamentType {
  /// free, open to everyone, resets every month, ranked by total steps
  publicMonthly,

  /// paid for by a brand, usually a step target ("walk 100K in 2 weeks")
  sponsored,
}

class Prize {
  const Prize({required this.place, required this.description});

  final String place; // e.g. "1st", "Top 10", "Everyone who finishes"
  final String description;
}

/// a public competition, if [targetSteps] is set it's a target challenge
/// otherwise it's a ranked leaderboard
class Tournament {
  Tournament({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.sponsor,
    required this.startDate,
    required this.endDate,
    required this.prizes,
    required this.competitors,
    this.targetSteps,
    this.joinedAt,
  });

  final String id;
  final String title;
  final String description;
  final TournamentType type;
  final String sponsor;
  final DateTime startDate;
  final DateTime endDate; // exclusive
  final List<Prize> prizes;

  /// other walkers in the tournament (the current user is added on the fly)
  final List<LeaderboardEntry> competitors;
  final int? targetSteps;

  /// null until the current user joins
  DateTime? joinedAt;

  bool get joined => joinedAt != null;
  bool get isTargetChallenge => targetSteps != null;
  int get entrants => competitors.length + (joined ? 1 : 0);
}
