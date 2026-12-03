/// turns two readings of the phone's step counter into "new steps". the
/// hardware counter is a running total since the phone last booted, so no
/// previous reading (first launch) gives 0 since we don't credit steps from
/// before WalkQuest was installed, total went up gives the difference, and
/// total went down means the phone rebooted and the counter restarted at 0
/// so everything in the current total is new
int stepDelta({required int? previousTotal, required int currentTotal}) {
  if (previousTotal == null || currentTotal < 0) return 0;
  if (currentTotal >= previousTotal) return currentTotal - previousTotal;
  return currentTotal;
}
