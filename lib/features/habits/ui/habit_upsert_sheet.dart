import 'package:flutter/material.dart';

import '../../../core/models/habit.dart';
import '../../../core/time/time_utils.dart';
import '../../../core/widgets/adaptive_modal.dart';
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
    return showAdaptiveModal<void>(
      context,
      child: HabitUpsertSheet(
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

  Widget _tonalCard({required BorderRadius radius, required Widget child}) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: radius),
      child: child,
    );
  }

  Widget _dayToggle(int weekday, String letter) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _days.contains(weekday);
    // Don't allow removing the last remaining day, like Grit.
    final locked = selected && _days.length == 1;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: selected ? scheme.primary : scheme.secondaryContainer,
        clipBehavior: Clip.antiAlias,
        // Selected is squarer, unselected is a pill, like Grit's ToggleButton.
        shape: selected
            ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
            : const StadiumBorder(),
        child: InkWell(
          onTap: locked
              ? null
              : () => setState(() {
                  if (selected) {
                    _days.remove(weekday);
                  } else {
                    _days.add(weekday);
                  }
                }),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Center(
              child: Text(
                letter,
                style: TextStyle(
                  color: selected
                      ? scheme.onPrimary
                      : scheme.onSecondaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final canSave = _title.text.trim().isNotEmpty && _days.isNotEmpty;
    final weekdayLabels = shortWeekdayNames(
      Localizations.localeOf(context).toString(),
    );

    const outer = Radius.circular(16);
    const inner = Radius.circular(4);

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
          widget.isEdit ? l10n.editHabit : l10n.addHabit,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Title.
        TextField(
          controller: _title,
          autofocus: !widget.isEdit,
          maxLength: _maxTitle,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.title,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            counterText: '',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),

        // Description.
        TextField(
          controller: _description,
          maxLines: 2,
          minLines: 1,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.description,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),

        // Connected tonal cards: days, reminder, time (like Grit).
        _tonalCard(
          radius: const BorderRadius.vertical(top: outer, bottom: inner),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.selectDays, style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (var wd = 1; wd <= 7; wd++)
                      Expanded(child: _dayToggle(wd, weekdayLabels[wd - 1][0])),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 2),
        _tonalCard(
          radius: const BorderRadius.all(inner),
          child: SwitchListTile(
            contentPadding: const EdgeInsets.only(left: 16, right: 8),
            secondary: const Icon(Icons.alarm),
            title: Text(l10n.addReminder),
            subtitle: Text(l10n.addReminderDesc),
            value: _reminder,
            onChanged: (v) => setState(() => _reminder = v),
          ),
        ),
        const SizedBox(height: 2),
        _tonalCard(
          radius: const BorderRadius.vertical(top: inner, bottom: outer),
          child: ListTile(
            leading: const Icon(Icons.schedule),
            title: Text(l10n.selectTime),
            trailing: Text(
              formatTimeOfDay(_time, is24Hr: widget.is24Hr),
              style: theme.textTheme.titleMedium,
            ),
            onTap: _pickTime,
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
              child: Text(widget.isEdit ? l10n.save : l10n.addHabit),
            ),
          ],
        ),
      ],
    );
  }
}
