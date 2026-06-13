import '../models/analytics.dart';
import '../models/habit.dart';
import '../models/habit_status.dart';
import '../time/time_utils.dart';
import 'streak_utils.dart';

/// Pure assembly of analytics models from raw habits + statuses, ported from
/// HabitRepository's `getHabitsWithAnalytics` / `getOverallAnalytics`.

List<HabitWithAnalytics> buildHabitsWithAnalytics(
  List<Habit> habits,
  List<HabitStatus> statuses,
  int firstDayOfWeek,
) {
  final todayDate = today();
  return habits.map((habit) {
    final forHabit = statuses.where((s) => s.habitId == habit.id).toList();
    final dates = forHabit.map((s) => s.date).toList();
    return HabitWithAnalytics(
      habit: habit,
      statuses: forHabit,
      currentStreak: countCurrentStreak(dates, eligibleWeekdays: habit.days),
      bestStreak: countBestStreak(dates, eligibleWeekdays: habit.days),
      weeklyComparisonData: prepareLineChartData(firstDayOfWeek, forHabit),
      weekDayFrequencyData: prepareWeekDayFrequencyData(dates),
      startedDaysAgo: dateOnly(
        todayDate,
      ).difference(dateOnly(habit.time)).inDays,
      consistency: calculateConsistency(dates, habit.days),
    );
  }).toList();
}

/// Habit ids completed today.
List<int> completedHabitIdsToday(List<HabitStatus> statuses) {
  final todayDate = today();
  return statuses
      .where((s) => dateOnly(s.date) == todayDate)
      .map((s) => s.habitId)
      .toList();
}

OverallAnalytics buildOverallAnalytics(
  List<Habit> habits,
  List<HabitStatus> statuses,
) {
  final habitConsistencies = habits.map((habit) {
    final dates = statuses
        .where((s) => s.habitId == habit.id)
        .map((s) => s.date)
        .toList();
    return (habit.title, calculateConsistency(dates, habit.days));
  }).toList();

  final consistencies = habitConsistencies.map((e) => e.$2).toList();
  final overallConsistency = consistencies.isNotEmpty
      ? consistencies.reduce((a, b) => a + b) / consistencies.length
      : 0.0;

  final topHabits =
      (habitConsistencies.where((e) => e.$2 > 0).toList()
            ..sort((a, b) => b.$2.compareTo(a.$2)))
          .take(3)
          .map((e) => HabitRanking(title: e.$1, consistency: e.$2))
          .toList();

  return OverallAnalytics(
    heatMapData: prepareHeatMapData(statuses),
    weekDayFrequencyData: prepareWeekDayFrequencyData(
      statuses.map((s) => s.date).toList(),
    ),
    consistency: overallConsistency,
    topHabits: topHabits,
  );
}
