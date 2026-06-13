import 'package:flutter/material.dart';

import '../../../../core/time/time_utils.dart';

/// A GitHub-style heat map: one column per week, one cell per day, shaded by
/// the completion count for that date. Mirrors the original "Habit Heat Map".
class HabitHeatmap extends StatelessWidget {
  const HabitHeatmap({
    super.key,
    required this.data,
    this.weeks = 20,
    this.firstDayOfWeek = DateTime.monday,
  });

  /// Date (midnight) -> completion count.
  final Map<DateTime, int> data;
  final int weeks;
  final int firstDayOfWeek;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final todayDate = today();
    final maxCount = data.values.isEmpty
        ? 1
        : data.values.reduce((a, b) => a > b ? a : b);

    // Start at the beginning of the week, [weeks] weeks ago.
    final startOfThisWeek = _addDays(
      todayDate,
      -((todayDate.weekday - firstDayOfWeek) % 7),
    );
    final start = _addDays(startOfThisWeek, -(weeks - 1) * 7);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var w = 0; w < weeks; w++)
            Column(
              children: [
                for (var d = 0; d < 7; d++)
                  Builder(
                    builder: (context) {
                      final date = _addDays(start, w * 7 + d);
                      final isFuture = date.isAfter(todayDate);
                      final count = data[date] ?? 0;
                      final intensity = maxCount == 0 ? 0.0 : count / maxCount;
                      return Container(
                        width: 14,
                        height: 14,
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          color: isFuture
                              ? Colors.transparent
                              : count == 0
                              ? theme.colorScheme.surfaceContainerHighest
                              : Color.lerp(
                                  theme.colorScheme.primaryContainer,
                                  theme.colorScheme.primary,
                                  intensity,
                                ),
                        ),
                      );
                    },
                  ),
              ],
            ),
        ],
      ),
    );
  }

  DateTime _addDays(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);
}
