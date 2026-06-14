import 'package:flutter/material.dart';

import '../../../core/models/task.dart';
import '../../../core/time/time_utils.dart';

/// A single task row, styled like the original Grit: a filled card with no
/// checkbox. Tapping toggles completion; long-pressing opens the edit sheet.
/// Completed tasks use a muted container and a strikethrough title.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.is24Hour,
    required this.onToggle,
    required this.onEdit,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.trailing,
  });

  final Task task;
  final bool is24Hour;

  /// Called when the card is tapped (toggles completion).
  final VoidCallback onToggle;

  /// Called on long-press (opens the edit sheet).
  final VoidCallback onEdit;

  /// Corner radii, set by the parent so adjacent cards form a grouped list
  /// (large outer corners, small inner corners), like the original Grit.
  final BorderRadius borderRadius;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = task.status;

    final container = done
        ? scheme.surfaceContainerHighest
        : scheme.secondaryContainer;
    final content = done ? scheme.onSurface : scheme.onSecondaryContainer;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 1),
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: container,
      shape: RoundedRectangleBorder(borderRadius: borderRadius),
      child: InkWell(
        onTap: onToggle,
        onLongPress: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: content,
                        fontWeight: FontWeight.bold,
                        decoration: done
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    if (task.reminder != null) ...[
                      const SizedBox(height: 2),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.alarm, size: 12, color: content),
                          const SizedBox(width: 4),
                          Text(
                            '${formatDate(task.reminder!)} · '
                            '${formatTime(task.reminder!, is24Hr: is24Hour)}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: content,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null)
                IconTheme(
                  data: IconThemeData(color: content),
                  child: trailing!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
