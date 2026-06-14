import 'package:flutter/material.dart';

import '../../../core/models/category.dart';
import '../../../core/models/task.dart';
import '../../../core/time/time_utils.dart';
import '../../../core/widgets/adaptive_modal.dart';
import '../../../core/widgets/grit_choice_chip.dart';
import '../../../l10n/app_localizations.dart';

/// Bottom sheet to create or edit a task: title, category and an optional
/// date/time reminder. Mirrors the original TaskUpsertSheet.
class TaskUpsertSheet extends StatefulWidget {
  const TaskUpsertSheet({
    super.key,
    required this.task,
    required this.categories,
    required this.isEdit,
    required this.is24Hour,
    required this.onUpsert,
    this.onDelete,
  });

  final Task task;
  final List<Category> categories;
  final bool isEdit;
  final bool is24Hour;
  final ValueChanged<Task> onUpsert;
  final VoidCallback? onDelete;

  static Future<void> show(
    BuildContext context, {
    required Task task,
    required List<Category> categories,
    required bool isEdit,
    required bool is24Hour,
    required ValueChanged<Task> onUpsert,
    VoidCallback? onDelete,
  }) {
    return showAdaptiveModal<void>(
      context,
      child: TaskUpsertSheet(
        task: task,
        categories: categories,
        isEdit: isEdit,
        is24Hour: is24Hour,
        onUpsert: onUpsert,
        onDelete: onDelete,
      ),
    );
  }

  @override
  State<TaskUpsertSheet> createState() => _TaskUpsertSheetState();
}

class _TaskUpsertSheetState extends State<TaskUpsertSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.task.title,
  );
  late int _categoryId = widget.task.categoryId;
  late DateTime? _reminder = widget.task.reminder;

  static const _maxLength = 200;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickReminder() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _reminder ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_reminder ?? now),
    );
    if (time == null) return;
    setState(() {
      _reminder = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  bool get _reminderValid =>
      _reminder == null || _reminder!.isAfter(DateTime.now());

  void _save() {
    final title = _controller.text.trim();
    if (title.isEmpty || !_reminderValid) return;
    widget.onUpsert(
      widget.task.copyWith(
        title: title,
        categoryId: _categoryId,
        reminder: _reminder,
        clearReminder: _reminder == null,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final canSave = _controller.text.trim().isNotEmpty && _reminderValid;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header: pill badge + bold title, like Grit.
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              widget.isEdit ? Icons.edit : Icons.add,
              color: scheme.onPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.isEdit ? l10n.editTask : l10n.addTask,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Category picker (always shown).
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final c in widget.categories)
              GritChoiceChip(
                label: c.name,
                selected: _categoryId == c.id,
                onSelected: () => setState(() => _categoryId = c.id),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // Title.
        TextField(
          controller: _controller,
          autofocus: true,
          maxLength: _maxLength,
          maxLines: 3,
          minLines: 1,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: l10n.addTask,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            counterText: '',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),

        // Reminder: a tonal card with a switch, like Grit.
        Material(
          color: scheme.surfaceContainerHigh,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: SwitchListTile(
            contentPadding: const EdgeInsets.only(left: 16, right: 8),
            secondary: const Icon(Icons.alarm),
            title: Text(l10n.addReminder),
            subtitle: _reminder == null
                ? null
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${formatDate(_reminder!)} · '
                        '${formatTime(_reminder!, is24Hr: widget.is24Hour)}',
                      ),
                      if (!_reminderValid)
                        Text(
                          l10n.invalidDateTime,
                          style: TextStyle(color: scheme.error),
                        ),
                    ],
                  ),
            value: _reminder != null,
            onChanged: (checked) async {
              if (checked) {
                await _pickReminder();
              } else {
                setState(() => _reminder = null);
              }
            },
          ),
        ),
        const SizedBox(height: 16),

        // Actions: delete (edit only) + save.
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (widget.isEdit && widget.onDelete != null) ...[
              OutlinedButton(
                onPressed: () {
                  widget.onDelete!();
                  Navigator.of(context).pop();
                },
                child: Text(l10n.delete),
              ),
              const SizedBox(width: 8),
            ],
            FilledButton(
              onPressed: canSave ? _save : null,
              child: Text(widget.isEdit ? l10n.save : l10n.addTask),
            ),
          ],
        ),
      ],
    );
  }
}
