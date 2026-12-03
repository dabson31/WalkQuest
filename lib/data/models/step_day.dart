/// total steps for one calendar day
class StepDay {
  const StepDay({required this.date, required this.steps});

  final DateTime date; // date only (no time)
  final int steps;

  StepDay copyWith({int? steps}) =>
      StepDay(date: date, steps: steps ?? this.steps);
}
