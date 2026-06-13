import 'package:flutter/material.dart';

import '../../../core/models/habit.dart';
import '../../../core/time/time_utils.dart';
import '../../../l10n/app_localizations.dart';

/// Bottom sheet to create or edit a habit: title, description, time of day,
/// scheduled weekdays and a reminder toggle. Ported from HabitUpsertSheet.
class HabitUpsertSheet extends StatefulWidget {
  const HabitUpsertSheet({
    super.key,
    required this.habit,
    required this.isEdit,
    required this.is24Hr,
    required this.onUpsert,
    this.onDelete,
  });

  final Habit habit;
  final bool isEdit;
  final bool is24Hr;
  final ValueChanged<Habit> onUpsert;
  final VoidCallback? onDelete;

  static Future<void> show(
    BuildContext context, {
    required Habit habit,
    required bool isEdit,
    required bool is24Hr,
    required ValueChanged<Habit> onUpsert,
    VoidCallback? onDelete,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => HabitUpsertSheet(
        habit: habit,
        isEdit: isEdit,
        is24Hr: is24Hr,
        onUpsert: onUpsert,
        onDelete: onDelete,
      ),
    );
  }

  @override
  State<HabitUpsertSheet> createState() => _HabitUpsertSheetState();
}

class _HabitUpsertSheetState extends State<HabitUpsertSheet> {
  late final TextEditingController _title = TextEditingController(
    text: widget.habit.title,
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.habit.description,
  );
  late TimeOfDay _time = TimeOfDay.fromDateTime(widget.habit.time);
  late final Set<int> _days = {...widget.habit.days};
  late bool _reminder = widget.habit.reminder;

  static const _maxTitle = 50;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty || _days.isEmpty) return;
    final now = DateTime.now();
    final time = DateTime(
      now.year,
      now.month,
      now.day,
      _time.hour,
      _time.minute,
    );
    widget.onUpsert(
      widget.habit.copyWith(
        title: title,
        description: _description.text.trim(),
        time: time,
        days: _days,
        reminder: _reminder,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final canSave = _title.text.trim().isNotEmpty && _days.isNotEmpty;
    final weekdayLabels = shortWeekdayNames(
      Localizations.localeOf(context).toString(),
    );

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.isEdit ? l10n.editHabit : l10n.addHabit,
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
              controller: _title,
              autofocus: !widget.isEdit,
              maxLength: _maxTitle,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.title,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _description,
              maxLines: 2,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.description,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title: Text(l10n.selectTime),
              trailing: Text(
                formatTimeOfDay(_time, is24Hr: widget.is24Hr),
                style: theme.textTheme.titleMedium,
              ),
              onTap: _pickTime,
            ),
            const SizedBox(height: 8),
            Text(l10n.selectDays, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [
                for (var wd = 1; wd <= 7; wd++)
                  FilterChip(
                    label: Text(weekdayLabels[wd - 1]),
                    selected: _days.contains(wd),
                    onSelected: (sel) => setState(() {
                      if (sel) {
                        _days.add(wd);
                      } else {
                        _days.remove(wd);
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _reminder,
              onChanged: (v) => setState(() => _reminder = v),
              title: Text(l10n.addReminder),
              subtitle: Text(l10n.addReminderDesc),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: canSave ? _save : null,
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
