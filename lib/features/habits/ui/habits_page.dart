import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/habit.dart';
import '../../../core/time/time_utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/settings_controller.dart';
import '../habits_controller.dart';
import 'habit_card.dart';
import 'habit_upsert_sheet.dart';

class HabitsPage extends ConsumerWidget {
  const HabitsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(habitsControllerProvider);
    final controller = ref.read(habitsControllerProvider.notifier);
    final completedIds = state.completedHabitIds.toSet();

    void addHabit() {
      HabitUpsertSheet.show(
        context,
        habit: Habit(
          title: '',
          description: '',
          time: DateTime.now(),
          days: const {1, 2, 3, 4, 5, 6, 7},
          index: state.habitsWithAnalytics.length,
          reminder: false,
        ),
        isEdit: false,
        is24Hr: state.is24Hr,
        onUpsert: controller.upsertHabit,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.habits),
        actionsPadding: const EdgeInsets.only(right: 8),
        actions: [
          IconButton(
            icon: const Icon(Icons.insights_outlined),
            tooltip: l10n.overallAnalytics,
            onPressed: () => context.go('/habits/overall'),
          ),
          IconButton(
            icon: Icon(
              state.compactView
                  ? Icons.view_agenda_outlined
                  : Icons.view_compact_outlined,
            ),
            tooltip: l10n.lookAndFeel,
            onPressed: () => ref
                .read(settingsControllerProvider.notifier)
                .setCompactView(!state.compactView),
          ),
          if (state.habitsWithAnalytics.length > 1)
            IconButton(
              isSelected: state.editMode,
              icon: const Icon(Icons.swap_vert),
              selectedIcon: const Icon(Icons.check),
              tooltip: l10n.editCategories,
              onPressed: () => controller.setEditMode(!state.editMode),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(l10n.addHabit),
        onPressed: addHabit,
      ),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : state.habitsWithAnalytics.isEmpty
          ? Center(child: Text(l10n.add))
          : _HabitList(editMode: state.editMode, completedIds: completedIds),
    );
  }
}

class _HabitList extends ConsumerWidget {
  const _HabitList({required this.editMode, required this.completedIds});

  final bool editMode;
  final Set<int> completedIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(habitsControllerProvider);
    final controller = ref.read(habitsControllerProvider.notifier);
    final habits = state.habitsWithAnalytics;

    void editHabit(Habit habit) => HabitUpsertSheet.show(
      context,
      habit: habit,
      isEdit: true,
      is24Hr: state.is24Hr,
      onUpsert: controller.upsertHabit,
      onDelete: () => controller.deleteHabit(habit),
    );

    if (editMode) {
      return ReorderableListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
        buildDefaultDragHandles: false,
        itemCount: habits.length,
        onReorderItem: (oldIndex, newIndex) {
          final list = habits.map((a) => a.habit).toList();
          final moved = list.removeAt(oldIndex);
          list.insert(newIndex, moved);
          controller.reorderHabits(list);
        },
        itemBuilder: (context, index) {
          final data = habits[index];
          return HabitCard(
            key: ValueKey('reorder_${data.habit.id}'),
            data: data,
            completed: completedIds.contains(data.habit.id),
            compactView: state.compactView,
            is24Hr: state.is24Hr,
            onToggleToday: () {},
            onOpenAnalytics: () {},
            dragHandle: ReorderableDragStartListener(
              index: index,
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Icons.drag_handle),
              ),
            ),
          );
        },
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
      itemCount: habits.length,
      itemBuilder: (context, index) {
        final data = habits[index];
        return GestureDetector(
          onLongPress: () => editHabit(data.habit),
          child: HabitCard(
            key: ValueKey(data.habit.id),
            data: data,
            completed: completedIds.contains(data.habit.id),
            compactView: state.compactView,
            is24Hr: state.is24Hr,
            onToggleToday: () => controller.toggleStatus(data.habit, today()),
            onOpenAnalytics: () =>
                context.go('/habits/analytics/${data.habit.id}'),
          ),
        );
      },
    );
  }
}
