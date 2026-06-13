import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/streak_utils.dart';
import '../../../core/models/analytics.dart';
import '../../../l10n/app_localizations.dart';
import '../habits_controller.dart';
import 'widgets/habit_heatmap.dart';
import 'widgets/stat_card.dart';

/// Analytics for a single habit: streaks, consistency, weekly comparison line
/// chart, weekday breakdown bar chart, and the heat map.
class HabitAnalyticsPage extends ConsumerWidget {
  const HabitAnalyticsPage({super.key, required this.habitId});

  final int habitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(habitsControllerProvider);
    HabitWithAnalytics? data;
    for (final a in state.habitsWithAnalytics) {
      if (a.habit.id == habitId) {
        data = a;
        break;
      }
    }

    if (data == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.notEnoughData)),
      );
    }

    final habit = data.habit;
    return Scaffold(
      appBar: AppBar(title: Text(habit.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (habit.description.isNotEmpty) ...[
            Text(
              habit.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
          ],
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.local_fire_department,
                  label: l10n.streak,
                  value: '${data.currentStreak}',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  icon: Icons.emoji_events_outlined,
                  label: l10n.bestStreak,
                  value: '${data.bestStreak}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.percent,
                  label: l10n.consistency,
                  value: '${(data.consistency * 100).round()}%',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  icon: Icons.event_outlined,
                  label: l10n.startedOn,
                  value: '${data.startedDaysAgo}d',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _SectionTitle(l10n.weeklyGraph),
          SizedBox(
            height: 180,
            child: _WeeklyLineChart(values: data.weeklyComparisonData),
          ),
          const SizedBox(height: 24),
          _SectionTitle(l10n.weekBreakdown),
          SizedBox(
            height: 180,
            child: _WeekdayBarChart(data: data.weekDayFrequencyData),
          ),
          const SizedBox(height: 24),
          _SectionTitle(l10n.habitMap),
          HabitHeatmap(
            data: prepareHeatMapData(data.statuses),
            firstDayOfWeek: state.startOfWeek,
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _WeeklyLineChart extends StatelessWidget {
  const _WeeklyLineChart({required this.values});
  final List<double> values;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Show the last 16 weeks for readability.
    final shown = values.length > 16
        ? values.sublist(values.length - 16)
        : values;
    final spots = [
      for (var i = 0; i < shown.length; i++) FlSpot(i.toDouble(), shown[i]),
    ];
    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 7,
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: theme.colorScheme.primary,
            barWidth: 3,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: theme.colorScheme.primary.withValues(alpha: 0.15),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekdayBarChart extends StatelessWidget {
  const _WeekdayBarChart({required this.data});
  final Map<String, int> data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final keys = data.keys.toList();
    final maxVal = data.values.isEmpty
        ? 1
        : data.values.reduce((a, b) => a > b ? a : b).clamp(1, 1 << 30);
    return BarChart(
      BarChartData(
        maxY: maxVal.toDouble(),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= keys.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(keys[i], style: theme.textTheme.labelSmall),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < keys.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: (data[keys[i]] ?? 0).toDouble(),
                  color: theme.colorScheme.primary,
                  width: 14,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
