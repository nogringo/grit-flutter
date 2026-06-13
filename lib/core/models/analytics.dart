import 'package:flutter/foundation.dart';

import 'habit.dart';
import 'habit_status.dart';

/// Grouped model for a [habit] and its analytics computed from [statuses].
/// Ported from core/habits/HabitWithAnalytics.kt.
@immutable
class HabitWithAnalytics {
  const HabitWithAnalytics({
    required this.habit,
    required this.consistency,
    required this.statuses,
    required this.weeklyComparisonData,
    required this.weekDayFrequencyData,
    required this.currentStreak,
    required this.bestStreak,
    required this.startedDaysAgo,
  });

  final Habit habit;
  final double consistency;
  final List<HabitStatus> statuses;

  /// One value per week (bounded 0..7).
  final List<double> weeklyComparisonData;

  /// Abbreviated weekday name -> completion count.
  final Map<String, int> weekDayFrequencyData;
  final int currentStreak;
  final int bestStreak;
  final int startedDaysAgo;
}

/// A single habit's ranking entry in the overall analytics.
@immutable
class HabitRanking {
  const HabitRanking({required this.title, required this.consistency});

  final String title;
  final double consistency;
}

/// Cross-habit analytics. Ported from core/habits/OverallAnalytics.kt.
@immutable
class OverallAnalytics {
  const OverallAnalytics({
    this.heatMapData = const {},
    this.weekDayFrequencyData = const {},
    this.completedHabits,
    this.consistency = 0,
    this.topHabits = const [],
  });

  /// Date -> number of habits completed that day.
  final Map<DateTime, int> heatMapData;
  final Map<String, int> weekDayFrequencyData;

  /// A selected date and the titles of habits completed on it.
  final MapEntry<DateTime, List<String>>? completedHabits;
  final double consistency;
  final List<HabitRanking> topHabits;

  OverallAnalytics copyWith({
    Map<DateTime, int>? heatMapData,
    Map<String, int>? weekDayFrequencyData,
    MapEntry<DateTime, List<String>>? completedHabits,
    bool clearCompletedHabits = false,
    double? consistency,
    List<HabitRanking>? topHabits,
  }) {
    return OverallAnalytics(
      heatMapData: heatMapData ?? this.heatMapData,
      weekDayFrequencyData: weekDayFrequencyData ?? this.weekDayFrequencyData,
      completedHabits: clearCompletedHabits
          ? null
          : (completedHabits ?? this.completedHabits),
      consistency: consistency ?? this.consistency,
      topHabits: topHabits ?? this.topHabits,
    );
  }
}
