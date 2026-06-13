import 'package:flutter/foundation.dart';

import '../../core/models/analytics.dart';

/// UI state for the habits feature. Ported from HabitState.kt.
@immutable
class HabitState {
  const HabitState({
    this.habitsWithAnalytics = const [],
    this.completedHabitIds = const [],
    this.overallAnalytics = const OverallAnalytics(),
    this.compactView = false,
    this.startOfWeek = 1,
    this.is24Hr = false,
    this.editMode = false,
    this.loading = true,
  });

  final List<HabitWithAnalytics> habitsWithAnalytics;
  final List<int> completedHabitIds;
  final OverallAnalytics overallAnalytics;
  final bool compactView;
  final int startOfWeek;
  final bool is24Hr;
  final bool editMode;
  final bool loading;

  HabitState copyWith({
    List<HabitWithAnalytics>? habitsWithAnalytics,
    List<int>? completedHabitIds,
    OverallAnalytics? overallAnalytics,
    bool? compactView,
    int? startOfWeek,
    bool? is24Hr,
    bool? editMode,
    bool? loading,
  }) {
    return HabitState(
      habitsWithAnalytics: habitsWithAnalytics ?? this.habitsWithAnalytics,
      completedHabitIds: completedHabitIds ?? this.completedHabitIds,
      overallAnalytics: overallAnalytics ?? this.overallAnalytics,
      compactView: compactView ?? this.compactView,
      startOfWeek: startOfWeek ?? this.startOfWeek,
      is24Hr: is24Hr ?? this.is24Hr,
      editMode: editMode ?? this.editMode,
      loading: loading ?? this.loading,
    );
  }
}
