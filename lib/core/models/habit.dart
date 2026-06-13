import 'package:flutter/foundation.dart';

/// Domain model for a habit. Ported from core/habits/Habit.kt.
///
/// [days] holds the weekdays the habit recurs on, using Dart's
/// [DateTime.weekday] convention (Mon = 1 .. Sun = 7).
@immutable
class Habit {
  const Habit({
    this.id = 0,
    required this.title,
    required this.description,
    required this.time,
    required this.days,
    required this.index,
    required this.reminder,
  });

  final int id;
  final String title;
  final String description;

  /// Time of day the habit should be done (date part is ignored for scheduling).
  final DateTime time;

  /// Weekdays the habit recurs on (Mon = 1 .. Sun = 7).
  final Set<int> days;
  final int index;
  final bool reminder;

  Habit copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? time,
    Set<int>? days,
    int? index,
    bool? reminder,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      time: time ?? this.time,
      days: days ?? this.days,
      index: index ?? this.index,
      reminder: reminder ?? this.reminder,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Habit &&
          other.id == id &&
          other.title == title &&
          other.description == description &&
          other.time == time &&
          setEquals(other.days, days) &&
          other.index == index &&
          other.reminder == reminder;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    time,
    Object.hashAllUnordered(days),
    index,
    reminder,
  );
}
