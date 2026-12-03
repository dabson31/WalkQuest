/// the signed-in walker, mutable on purpose to keep the MVP simple
class UserProfile {
  UserProfile({
    required this.id,
    required this.name,
    required this.dailyGoal,
    required this.pointsBalance,
    required this.lifetimePoints,
  });

  final String id;
  String name;

  /// steps per day needed for the goal bonus
  int dailyGoal;

  /// points available to spend on rewards
  int pointsBalance;

  /// points ever earned (never goes down when redeeming)
  int lifetimePoints;
}
