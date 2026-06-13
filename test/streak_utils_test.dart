import 'package:flutter_test/flutter_test.dart';
import 'package:grit_flutter/core/analytics/streak_utils.dart';
import 'package:grit_flutter/core/models/habit_status.dart';
import 'package:grit_flutter/core/time/time_utils.dart';

void main() {
  final t = today();
  DateTime daysAgo(int n) => DateTime(t.year, t.month, t.day - n);

  group('countCurrentStreak (all weekdays eligible)', () {
    test('empty -> 0', () {
      expect(countCurrentStreak([]), 0);
    });

    test('today only -> 1', () {
      expect(countCurrentStreak([daysAgo(0)]), 1);
    });

    test('3 consecutive days ending today -> 3', () {
      expect(countCurrentStreak([daysAgo(2), daysAgo(1), daysAgo(0)]), 3);
    });

    test('consecutive days ending yesterday -> streak preserved', () {
      // Last completion was yesterday, no eligible day missed before today.
      expect(countCurrentStreak([daysAgo(2), daysAgo(1)]), 2);
    });

    test(
      'a missed eligible day between last completion and today breaks it',
      () {
        // Completed 3 and 2 days ago, then missed both yesterday -> 0.
        expect(countCurrentStreak([daysAgo(3), daysAgo(2)]), 0);
      },
    );

    test('gap inside the history breaks the current run', () {
      // 5,4 days ago then today: gap between 4-days-ago and today breaks it.
      expect(countCurrentStreak([daysAgo(5), daysAgo(4), daysAgo(0)]), 1);
    });
  });

  group('countCurrentStreak with restricted eligible weekdays', () {
    test('non-eligible day in the gap does not break the streak', () {
      // Eligible only on the weekdays of "2 days ago" and "today"; the day in
      // between is not eligible, so the two completions still count as a streak.
      final eligible = {daysAgo(2).weekday, daysAgo(0).weekday};
      // Ensure the in-between day is genuinely a different, non-eligible weekday.
      if (eligible.contains(daysAgo(1).weekday)) {
        // Skip the rare calendar alignment where the middle day collides.
        return;
      }
      expect(
        countCurrentStreak([
          daysAgo(2),
          daysAgo(0),
        ], eligibleWeekdays: eligible),
        2,
      );
    });
  });

  group('countBestStreak', () {
    test('empty -> 0', () {
      expect(countBestStreak([]), 0);
    });

    test('finds the longest run anywhere in history', () {
      final dates = [
        daysAgo(20),
        daysAgo(10), daysAgo(9), daysAgo(8), daysAgo(7), // run of 4
        daysAgo(2), daysAgo(1), // run of 2
      ];
      expect(countBestStreak(dates), 4);
    });

    test('single date -> 1', () {
      expect(countBestStreak([daysAgo(5)]), 1);
    });
  });

  group('calculateConsistency', () {
    test('empty -> 0', () {
      expect(calculateConsistency([], {1, 2, 3, 4, 5, 6, 7}), 0);
    });

    test('every day since first completion -> 1.0', () {
      final dates = [daysAgo(2), daysAgo(1), daysAgo(0)];
      expect(
        calculateConsistency(dates, {1, 2, 3, 4, 5, 6, 7}),
        closeTo(1.0, 1e-9),
      );
    });

    test('half the eligible days completed -> ~0.5', () {
      // 4 day window (3..0 days ago = 4 days), 2 completed.
      final dates = [daysAgo(3), daysAgo(1)];
      expect(
        calculateConsistency(dates, {1, 2, 3, 4, 5, 6, 7}),
        closeTo(0.5, 1e-9),
      );
    });
  });

  group('frequency & heatmap', () {
    test('prepareWeekDayFrequencyData counts per weekday, Mon..Sun keys', () {
      final monday = _mostRecentWeekday(t, DateTime.monday);
      final data = prepareWeekDayFrequencyData([monday, monday]);
      expect(data.keys.toList(), weekdayAbbreviations);
      expect(data['Mon'], 2);
      expect(data['Tue'], 0);
    });

    test('prepareHeatMapData aggregates completions per date', () {
      final statuses = [
        HabitStatus(habitId: 1, date: daysAgo(1)),
        HabitStatus(habitId: 2, date: daysAgo(1)),
        HabitStatus(habitId: 1, date: daysAgo(0)),
      ];
      final map = prepareHeatMapData(statuses);
      expect(
        map[DateTime(daysAgo(1).year, daysAgo(1).month, daysAgo(1).day)],
        2,
      );
      expect(map[DateTime(t.year, t.month, t.day)], 1);
    });

    test('prepareLineChartData returns 53 values bounded 0..7', () {
      final statuses = [
        for (var i = 0; i < 10; i++) HabitStatus(habitId: 1, date: daysAgo(i)),
      ];
      final values = prepareLineChartData(DateTime.monday, statuses);
      expect(values.length, 53);
      expect(values.every((v) => v >= 0 && v <= 7), isTrue);
    });
  });
}

/// Returns the most recent date (<= [from]) that falls on [weekday].
DateTime _mostRecentWeekday(DateTime from, int weekday) {
  var d = DateTime(from.year, from.month, from.day);
  while (d.weekday != weekday) {
    d = DateTime(d.year, d.month, d.day - 1);
  }
  return d;
}
