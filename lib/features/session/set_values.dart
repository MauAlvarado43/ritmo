import '../../domain/doc.dart';

/// What is lifted in a set: weight and repetitions, or seconds.
class SetValues {
  const SetValues({this.lb, this.reps, this.seconds});
  factory SetValues.of(Doc set) =>
      SetValues(lb: set['weight_lb'], reps: set['reps'], seconds: set['seconds']);
  final num? lb;
  final int? reps, seconds;

  SetValues copyWith({num? lb, int? reps, int? seconds}) =>
      SetValues(lb: lb ?? this.lb, reps: reps ?? this.reps, seconds: seconds ?? this.seconds);

  /// What changes of a stored set. A weight of zero is no weight.
  Doc changes({required bool timed}) =>
      timed ? {'seconds': seconds ?? 40} : {'weight_lb': lb == 0 ? null : lb, 'reps': reps ?? 10};
}
