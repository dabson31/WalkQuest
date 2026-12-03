/// rough estimates shown on the Today screen, based on an average stride
/// (0.76 m) and ~0.04 kcal per step
class ActivityStats {
  ActivityStats._();

  static int distanceMeters(int steps) => (steps * 0.762).round();

  static int calories(int steps) => (steps * 0.04).round();
}
