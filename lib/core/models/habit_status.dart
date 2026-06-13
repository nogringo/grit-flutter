import 'package:flutter/foundation.dart';

/// A record that a habit was completed on a given [date].
/// Ported from core/habits/HabitStatus.kt.
@immutable
class HabitStatus {
  const HabitStatus({this.id = 0, required this.habitId, required this.date});

  final int id;
  final int habitId;

  /// The day the habit was completed (time part is normalised to midnight).
  final DateTime date;

  HabitStatus copyWith({int? id, int? habitId, DateTime? date}) {
    return HabitStatus(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      date: date ?? this.date,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitStatus &&
          other.id == id &&
          other.habitId == habitId &&
          other.date == date;

  @override
  int get hashCode => Object.hash(id, habitId, date);
}
