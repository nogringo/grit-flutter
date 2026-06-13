import 'package:flutter/material.dart';

import '../../../core/models/task.dart';
import '../../../core/time/time_utils.dart';

/// A single task row: a completion checkbox, the title and an optional
/// reminder chip. Tapping the row opens the edit sheet.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.is24Hour,
    required this.onToggle,
    required this.onTap,
    this.trailing,
  });

  final Task task;
  final bool is24Hour;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 3),
      clipBehavior: Clip.antiAlias,
      color: theme.colorScheme.surfaceContainer,
      child: ListTile(
        onTap: onTap,
        leading: Checkbox(
          value: task.status,
          onChanged: (v) => onToggle(v ?? false),
        ),
        title: Text(
          task.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: task.status
              ? theme.textTheme.bodyLarge?.copyWith(
                  decoration: TextDecoration.lineThrough,
                  color: theme.colorScheme.onSurfaceVariant,
                )
              : theme.textTheme.bodyLarge,
        ),
        subtitle: task.reminder != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.notifications_outlined, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    '${formatDate(task.reminder!)} · '
                    '${formatTime(task.reminder!, is24Hr: is24Hour)}',
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              )
            : null,
        trailing: trailing,
      ),
    );
  }
}
