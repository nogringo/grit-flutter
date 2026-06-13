import 'package:flutter/material.dart';

import '../../../core/models/category.dart';
import '../../../core/models/task.dart';
import '../../../core/time/time_utils.dart';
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
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => TaskUpsertSheet(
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

  void _save() {
    final title = _controller.text.trim();
    if (title.isEmpty) return;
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
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.isEdit ? l10n.editTask : l10n.addTask,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              if (widget.isEdit && widget.onDelete != null)
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: l10n.delete,
                  onPressed: () {
                    widget.onDelete!();
                    Navigator.of(context).pop();
                  },
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLength: _maxLength,
            maxLines: 3,
            minLines: 1,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.title,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          if (widget.categories.length > 1)
            DropdownButtonFormField<int>(
              initialValue: _categoryId,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: [
                for (final c in widget.categories)
                  DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => setState(() => _categoryId = v ?? _categoryId),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.notifications_outlined),
                  label: Text(
                    _reminder == null
                        ? l10n.addReminder
                        : '${formatDate(_reminder!)} · '
                              '${formatTime(_reminder!, is24Hr: widget.is24Hour)}',
                  ),
                  onPressed: _pickReminder,
                ),
              ),
              if (_reminder != null)
                IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() => _reminder = null),
                ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _save, child: Text(l10n.save)),
        ],
      ),
    );
  }
}
