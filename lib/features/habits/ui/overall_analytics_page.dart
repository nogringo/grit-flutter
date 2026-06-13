import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../habits_controller.dart';
import 'widgets/habit_heatmap.dart';
import 'widgets/stat_card.dart';

/// Cross-habit analytics: overall consistency, top habits and a combined
/// heat map. Mirrors the original "Overall Analytics".
class OverallAnalyticsPage extends ConsumerWidget {
  const OverallAnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(habitsControllerProvider);
    final analytics = state.overallAnalytics;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.overallAnalytics)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StatCard(
            icon: Icons.percent,
            label: l10n.consistency,
            value: '${(analytics.consistency * 100).round()}%',
          ),
          const SizedBox(height: 24),
          Text(l10n.habitMap, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          HabitHeatmap(
            data: analytics.heatMapData,
            firstDayOfWeek: state.startOfWeek,
          ),
          const SizedBox(height: 24),
          if (analytics.topHabits.isNotEmpty) ...[
            Text(l10n.habits, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final ranking in analytics.topHabits)
              ListTile(
                leading: const Icon(Icons.star_outline),
                title: Text(ranking.title),
                trailing: Text('${(ranking.consistency * 100).round()}%'),
              ),
          ] else
            Center(child: Text(l10n.notEnoughData)),
        ],
      ),
    );
  }
}
