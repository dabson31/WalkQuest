/// small date helpers, kept free of Flutter imports so services can use them
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// adds (or subtracts) whole calendar days, safe across daylight-saving changes
DateTime addDays(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

DateTime startOfMonth(DateTime d) => DateTime(d.year, d.month, 1);

/// exclusive end: the first moment of the next month
DateTime startOfNextMonth(DateTime d) => DateTime(d.year, d.month + 1, 1);

int daysLeft(DateTime endExclusive, DateTime now) {
  final diff = dateOnly(endExclusive).difference(dateOnly(now)).inDays;
  return diff < 0 ? 0 : diff;
}
