import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/category.dart';
import '../../../core/models/task.dart';
import '../../../l10n/app_localizations.dart';
import '../task_state.dart';
import '../tasks_controller.dart';
import 'category_edit_dialog.dart';
import 'category_upsert_sheet.dart';
import 'task_tile.dart';
import 'task_upsert_sheet.dart';

class TasksPage extends ConsumerWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(tasksControllerProvider);
    final controller = ref.read(tasksControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.tasks),
            if (state.completedTasks.isNotEmpty)
              Text(
                '${state.completedTasks.length} ${l10n.completed}',
                style: Theme.of(context).textTheme.labelMedium,
              ),
          ],
        ),
        actionsPadding: const EdgeInsets.only(right: 8),
        actions: [
          if (state.completedTasks.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete),
              tooltip: l10n.delete,
              onPressed: () =>
                  _confirmDeleteCompleted(context, controller, l10n),
            ),
          if (state.currentTasks.length > 1)
            IconButton.filledTonal(
              isSelected: state.editMode,
              icon: const Icon(Icons.reorder),
              tooltip: l10n.reorderTasks,
              // Circle when inactive, rounded square when active (like Grit).
              style: IconButton.styleFrom(
                shape: state.editMode
                    ? RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      )
                    : const CircleBorder(),
              ),
              onPressed: () => controller.setEditMode(!state.editMode),
            ),
        ],
      ),
      floatingActionButton: state.currentCategory == null
          ? null
          // Show the label only when the current category is empty (or on
          // wide screens), like Grit; otherwise show an icon-only FAB.
          : (state.currentTasks.isEmpty ||
                    MediaQuery.of(context).size.width >= 600)
              ? FloatingActionButton.extended(
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addTask),
                  onPressed: () => _addTask(context, state, controller),
                )
              : FloatingActionButton(
                  tooltip: l10n.addTask,
                  onPressed: () => _addTask(context, state, controller),
                  child: const Icon(Icons.add),
                ),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _CategorySelector(
                  state: state,
                  onSelect: controller.changeCategory,
                  onAddCategory: () => _addCategory(context, state, controller),
                  onEditCategories: () => CategoryEditDialog.show(context),
                ),
                Expanded(
                  child: _TaskListView(state: state, controller: controller),
                ),
              ],
            ),
    );
  }

  void _addTask(
    BuildContext context,
    TaskState state,
    TasksController controller,
  ) {
    final category = state.currentCategory!;
    TaskUpsertSheet.show(
      context,
      task: Task(
        categoryId: category.id,
        title: '',
        index: state.currentTasks.length,
      ),
      categories: state.categories,
      isEdit: false,
      is24Hour: state.is24Hour,
      onUpsert: controller.upsertTask,
    );
  }

  void _addCategory(
    BuildContext context,
    TaskState state,
    TasksController controller,
  ) {
    CategoryUpsertSheet.show(
      context,
      category: Category(name: '', index: state.categories.length),
      isEdit: false,
      onUpsert: controller.addCategory,
    );
  }

  Future<void> _confirmDeleteCompleted(
    BuildContext context,
    TasksController controller,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.warning),
        content: Text(l10n.deleteTasks),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await controller.deleteCompletedTasks();
    }
  }
}

class _CategorySelector extends StatelessWidget {
  const _CategorySelector({
    required this.state,
    required this.onSelect,
    required this.onAddCategory,
    required this.onEditCategories,
  });

  final TaskState state;
  final ValueChanged<Category> onSelect;
  final VoidCallback onAddCategory;
  final VoidCallback onEditCategories;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          for (final category in state.categories)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: ChoiceChip(
                label: Text(category.name),
                selected: category.id == state.currentCategory?.id,
                showCheckmark: false,
                side: BorderSide.none,
                shape: category.id == state.currentCategory?.id
                    ? null
                    : const StadiumBorder(),
                backgroundColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                selectedColor: Theme.of(context).colorScheme.primary,
                labelStyle: TextStyle(
                  color: category.id == state.currentCategory?.id
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                onSelected: (_) => onSelect(category),
              ),
            ),
          const SizedBox(width: 4),
          IconButton.filledTonal(
            icon: const Icon(Icons.add),
            tooltip: AppLocalizations.of(context).addCategory,
            onPressed: onAddCategory,
          ),
          // Explicit gap so the spacing is consistent across platforms
          // (desktop uses a compact VisualDensity that would otherwise make
          // the two buttons touch).
          const SizedBox(width: 4),
          IconButton.filledTonal(
            icon: const Icon(Icons.edit),
            tooltip: AppLocalizations.of(context).editCategories,
            onPressed: onEditCategories,
          ),
        ],
      ),
    );
  }
}

/// Corner radii for a card at [index] within a group of [count] cards, so
/// adjacent cards connect (16dp outer corners, 4dp inner), matching Grit.
BorderRadius _groupedRadius(int index, int count) {
  const r = Radius.circular(16);
  const c = Radius.circular(4);
  if (count <= 1) return const BorderRadius.all(r);
  if (index == 0) return const BorderRadius.vertical(top: r, bottom: c);
  if (index == count - 1) return const BorderRadius.vertical(top: c, bottom: r);
  return const BorderRadius.all(c);
}

class _TaskListView extends StatelessWidget {
  const _TaskListView({required this.state, required this.controller});

  final TaskState state;
  final TasksController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tasks = state.currentTasks;
    final completed = state.currentCompletedTasks;

    if (state.currentCategory == null) {
      return Center(child: Text(l10n.add));
    }
    if (tasks.isEmpty && completed.isEmpty) {
      return Center(child: Text(l10n.add));
    }

    void edit(Task task) => TaskUpsertSheet.show(
      context,
      task: task,
      categories: state.categories,
      isEdit: true,
      is24Hour: state.is24Hour,
      onUpsert: controller.upsertTask,
      onDelete: () => controller.deleteTask(task),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
      children: [
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: tasks.length,
          onReorderItem: (oldIndex, newIndex) {
            final list = [...tasks];
            final moved = list.removeAt(oldIndex);
            list.insert(newIndex, moved);
            controller.reorderTasks(list);
          },
          itemBuilder: (context, index) {
            final task = tasks[index];
            return TaskTile(
              key: ValueKey(task.id),
              task: task,
              is24Hour: state.is24Hour,
              borderRadius: _groupedRadius(index, tasks.length),
              // In reorder mode the card is for dragging only.
              onToggle: state.editMode
                  ? () {}
                  : () =>
                      controller.upsertTask(task.copyWith(status: !task.status)),
              onEdit: state.editMode ? () {} : () => edit(task),
              // The drag handle fades in/out with the reorder mode (no slide).
              trailing: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: state.editMode
                    ? ReorderableDragStartListener(
                        key: const ValueKey('handle'),
                        index: index,
                        child: const Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: Icon(Icons.drag_indicator),
                        ),
                      )
                    : const SizedBox.shrink(key: ValueKey('empty')),
              ),
            );
          },
        ),
        if (completed.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            l10n.completedToday,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 4),
          for (var i = 0; i < completed.length; i++)
            TaskTile(
              key: ValueKey(completed[i].id),
              task: completed[i],
              is24Hour: state.is24Hour,
              borderRadius: _groupedRadius(i, completed.length),
              onToggle: () => controller
                  .upsertTask(completed[i].copyWith(status: !completed[i].status)),
              onEdit: () => edit(completed[i]),
            ),
        ],
      ],
    );
  }
}
