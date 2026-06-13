import '../models/habit_status.dart';
import '../time/time_utils.dart';

/// Habit analytics, ported 1:1 from the original Kotlin
/// `androidApp/.../habits/data/repository/Util.kt`.
///
/// Weekdays use Dart's convention (Mon = 1 .. Sun = 7), which matches the
/// original `DayOfWeek.isoDayNumber`. All [DateTime] inputs are expected to be
/// date-only (midnight); helpers normalise defensively.

const _allWeekdays = {1, 2, 3, 4, 5, 6, 7};

/// English abbreviated weekday names, indexed Mon..Sun, matching the original
/// `DayOfWeekNames.ENGLISH_ABBREVIATED`. Used as stable map keys.
const weekdayAbbreviations = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

DateTime _d(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime _addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

/// Whole-day difference `to - from` (positive when [to] is after [from]).
int _daysUntil(DateTime from, DateTime to) =>
    _d(to).difference(_d(from)).inDays;

/// Whether [d2] is the next eligible day after [d1] (skipping non-eligible
/// days). Mirrors `areConsecutiveEligibleDays`.
bool areConsecutiveEligibleDays(
  DateTime d1,
  DateTime d2,
  Set<int> eligibleWeekdays,
) {
  var checkDate = _addDays(d1, 1);
  while (checkDate.isBefore(d2)) {
    if (eligibleWeekdays.contains(checkDate.weekday)) {
      return false;
    }
    checkDate = _addDays(checkDate, 1);
  }
  return checkDate == d2;
}

int countCurrentStreak(
  List<DateTime> dates, {
  Set<int> eligibleWeekdays = _allWeekdays,
}) {
  if (dates.isEmpty) return 0;

  final todayDate = today();
  final filtered =
      dates.map(_d).where((d) => eligibleWeekdays.contains(d.weekday)).toList()
        ..sort();

  if (filtered.isEmpty) return 0;

  final lastDate = filtered.last;

  // Account for eligible days missed between lastDate and today.
  final daysBetween = _daysUntil(lastDate, todayDate);
  if (daysBetween > 0) {
    var hasEligibleDayMissed = false;
    for (var i = 1; i <= daysBetween; i++) {
      final checkDate = _addDays(lastDate, i);
      if (eligibleWeekdays.contains(checkDate.weekday) &&
          checkDate.isBefore(todayDate)) {
        hasEligibleDayMissed = true;
        break;
      }
    }
    if (hasEligibleDayMissed) return 0;
  }

  var streak = 1;
  for (var i = filtered.length - 2; i >= 0; i--) {
    if (areConsecutiveEligibleDays(
      filtered[i],
      filtered[i + 1],
      eligibleWeekdays,
    )) {
      streak++;
    } else {
      break;
    }
  }
  return streak;
}

int countBestStreak(
  List<DateTime> dates, {
  Set<int> eligibleWeekdays = _allWeekdays,
}) {
  if (dates.isEmpty) return 0;

  final filtered =
      dates.map(_d).where((d) => eligibleWeekdays.contains(d.weekday)).toList()
        ..sort();
  if (filtered.isEmpty) return 0;

  var maxConsecutive = 1;
  var currentConsecutive = 1;

  for (var i = 1; i < filtered.length; i++) {
    if (areConsecutiveEligibleDays(
      filtered[i - 1],
      filtered[i],
      eligibleWeekdays,
    )) {
      currentConsecutive++;
    } else {
      maxConsecutive = maxConsecutive > currentConsecutive
          ? maxConsecutive
          : currentConsecutive;
      currentConsecutive = 1;
    }
  }

  return maxConsecutive > currentConsecutive
      ? maxConsecutive
      : currentConsecutive;
}

double calculateConsistency(List<DateTime> dates, Set<int> eligibleWeekdays) {
  final eligibleDates = dates
      .map(_d)
      .where((d) => eligibleWeekdays.contains(d.weekday))
      .toList();
  if (eligibleDates.isEmpty) return 0;

  var firstCompletionDate = eligibleDates.first;
  for (final d in eligibleDates) {
    if (d.isBefore(firstCompletionDate)) firstCompletionDate = d;
  }

  final todayDate = today();
  var totalEligibleDays = 0;
  var current = firstCompletionDate;
  while (!current.isAfter(todayDate)) {
    if (eligibleWeekdays.contains(current.weekday)) {
      totalEligibleDays++;
    }
    current = _addDays(current, 1);
  }

  return totalEligibleDays > 0 ? eligibleDates.length / totalEligibleDays : 0;
}

/// 53 values (weeks ago .. now), each the number of completions that week,
/// bounded 0..7. Mirrors `prepareLineChartData`.
List<double> prepareLineChartData(
  int firstDay,
  List<HabitStatus> habitStatuses,
) {
  const totalWeeks = 52;
  final todayDate = today();

  final startDateOfTodayWeek = _addDays(
    todayDate,
    -(todayDate.weekday - firstDay),
  );
  final startDateOfPeriod = _addDays(startDateOfTodayWeek, -totalWeeks * 7);

  final habitCompletionByWeek = <DateTime, int>{};
  for (final status in habitStatuses) {
    final date = _d(status.date);
    if (date.isBefore(startDateOfPeriod) || date.isAfter(todayDate)) continue;
    final daysFromFirstDay = (date.weekday - firstDay + 7) % 7;
    final weekKey = _addDays(date, -daysFromFirstDay);
    habitCompletionByWeek[weekKey] = (habitCompletionByWeek[weekKey] ?? 0) + 1;
  }

  return List<double>.generate(totalWeeks + 1, (i) {
    final weekKey = _addDays(startDateOfPeriod, i * 7);
    final count = (habitCompletionByWeek[weekKey] ?? 0).toDouble();
    return count.clamp(0.0, 7.0);
  });
}

/// Abbreviated weekday name -> completion count, ordered Mon..Sun.
Map<String, int> prepareWeekDayFrequencyData(List<DateTime> dates) {
  final dayFrequency = <int, int>{};
  for (final date in dates) {
    final wd = _d(date).weekday;
    dayFrequency[wd] = (dayFrequency[wd] ?? 0) + 1;
  }
  return {
    for (var wd = 1; wd <= 7; wd++)
      weekdayAbbreviations[wd - 1]: dayFrequency[wd] ?? 0,
  };
}

/// Date -> number of completions on that date.
Map<DateTime, int> prepareHeatMapData(List<HabitStatus> habitData) {
  final result = <DateTime, int>{};
  for (final status in habitData) {
    final date = _d(status.date);
    result[date] = (result[date] ?? 0) + 1;
  }
  return result;
}
