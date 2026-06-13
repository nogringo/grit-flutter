import 'package:flutter/material.dart';

import '../../../core/models/analytics.dart';
import '../../../core/time/time_utils.dart';
import '../../../l10n/app_localizations.dart';

/// A habit row in the list. Tapping the card toggles today's completion (only
/// when today is one of the habit's scheduled days). A trailing button opens
/// analytics. Ported from HabitCard.kt.
class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.data,
    required this.completed,
    required this.compactView,
    required this.is24Hr,
    required this.onToggleToday,
    required this.onOpenAnalytics,
    this.dragHandle,
  });

  final HabitWithAnalytics data;
  final bool completed;
  final bool compactView;
  final bool is24Hr;
  final VoidCallback onToggleToday;
  final VoidCallback onOpenAnalytics;
  final Widget? dragHandle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final canCompleteToday = data.habit.days.contains(today().weekday);

    final bg = completed
        ? theme.colorScheme.primaryContainer
        : theme.colorScheme.surfaceContainer;
    final fg = completed
        ? theme.colorScheme.onPrimaryContainer
        : theme.colorScheme.onSurface.withValues(
            alpha: canCompleteToday ? 1 : 0.7,
          );

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: bg,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: canCompleteToday ? onToggleToday : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Icon(
                completed ? Icons.check_circle : Icons.circle_outlined,
                color: fg,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.habit.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(color: fg),
                    ),
                    if (!compactView) ...[
                      const SizedBox(height: 2),
                      Text(
                        formatTime(data.habit.time, is24Hr: is24Hr),
                        style: theme.textTheme.bodySmall?.copyWith(color: fg),
                      ),
                      if (data.currentStreak > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.local_fire_department,
                                size: 16,
                                color: fg,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${data.currentStreak} · ${l10n.streak}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: fg,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ],
                ),
              ),
              if (dragHandle != null)
                dragHandle!
              else
                IconButton(
                  icon: Icon(Icons.bar_chart, color: fg),
                  tooltip: l10n.overallAnalytics,
                  onPressed: onOpenAnalytics,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
