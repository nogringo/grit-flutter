import 'package:flutter/foundation.dart' show immutable;

import '../../core/models/category.dart';
import '../../core/models/task.dart';

/// UI state for the tasks page. Ported from TaskState.kt.
@immutable
class TaskState {
  const TaskState({
    this.tasks = const {},
    this.currentCategory,
    this.completedTasks = const [],
    this.is24Hour = false,
    this.reorderTasks = true,
    this.editMode = false,
    this.loading = true,
  });

  final Map<Category, List<Task>> tasks;
  final Category? currentCategory;
  final List<Task> completedTasks;
  final bool is24Hour;
  final bool reorderTasks;

  /// Whether the manual drag-to-reorder mode is active (toggled from the top
  /// bar), as opposed to the [reorderTasks] preference.
  final bool editMode;
  final bool loading;

  /// Tasks for the currently selected category.
  List<Task> get currentTasks {
    if (currentCategory == null) return const [];
    for (final entry in tasks.entries) {
      if (entry.key.id == currentCategory!.id) return entry.value;
    }
    return const [];
  }

  /// Completed tasks belonging to the current category.
  List<Task> get currentCompletedTasks {
    if (currentCategory == null) return const [];
    return completedTasks
        .where((t) => t.categoryId == currentCategory!.id)
        .toList();
  }

  List<Category> get categories => tasks.keys.toList();

  TaskState copyWith({
    Map<Category, List<Task>>? tasks,
    Category? currentCategory,
    bool clearCurrentCategory = false,
    List<Task>? completedTasks,
    bool? is24Hour,
    bool? reorderTasks,
    bool? editMode,
    bool? loading,
  }) {
    return TaskState(
      tasks: tasks ?? this.tasks,
      currentCategory: clearCurrentCategory
          ? null
          : (currentCategory ?? this.currentCategory),
      completedTasks: completedTasks ?? this.completedTasks,
      is24Hour: is24Hour ?? this.is24Hour,
      reorderTasks: reorderTasks ?? this.reorderTasks,
      editMode: editMode ?? this.editMode,
      loading: loading ?? this.loading,
    );
  }
}
