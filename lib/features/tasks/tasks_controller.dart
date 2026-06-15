import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/category.dart';
import '../../core/models/task.dart';
import '../../core/notifications/notification_service.dart';
import '../settings/settings_controller.dart';
import 'task_state.dart';
import 'tasks_repository.dart';

final tasksControllerProvider = NotifierProvider<TasksController, TaskState>(
  TasksController.new,
);

/// Ported from TasksViewModel.kt. Observes the task/category streams and the
/// relevant settings, seeds a default category when empty, and applies actions.
///
/// Accumulated data lives in instance fields so it survives the [build] reruns
/// triggered when watched settings change. [build] must not read `state`
/// (it isn't initialised yet); it returns a freshly computed [TaskState].
class TasksController extends Notifier<TaskState> {
  StreamSubscription<Map<Category, List<Task>>>? _tasksSub;
  StreamSubscription<List<Task>>? _completedSub;

  Map<Category, List<Task>> _tasks = const {};
  List<Task> _completed = const [];
  int? _currentCategoryId;
  bool _loading = true;
  bool _seeding = false;

  bool _is24Hour = false;
  bool _reorderTasks = true;
  bool _editMode = false;

  TasksRepository get _repo => ref.read(tasksRepositoryProvider);
  NotificationService get _notifications =>
      ref.read(notificationServiceProvider);

  @override
  TaskState build() {
    ref.onDispose(() {
      _tasksSub?.cancel();
      _completedSub?.cancel();
    });

    final settings = ref.watch(settingsControllerProvider);
    _is24Hour = settings.is24Hr;
    _reorderTasks = settings.taskReorderEnabled;

    _tasksSub ??= _repo.watchTasksByCategory().listen(_onTasks);
    _completedSub ??= _repo.watchCompletedTasks().listen((completed) {
      _completed = completed;
      state = _compute();
    });

    return _compute();
  }

  TaskState _compute() {
    final keys = _tasks.keys.toList();
    Category? current;
    if (_currentCategoryId != null) {
      for (final c in keys) {
        if (c.id == _currentCategoryId) {
          current = c;
          break;
        }
      }
    }
    current ??= keys.isNotEmpty ? keys.first : null;
    _currentCategoryId = current?.id;

    return TaskState(
      tasks: _tasks,
      currentCategory: current,
      completedTasks: _completed,
      is24Hour: _is24Hour,
      reorderTasks: _reorderTasks,
      editMode: _editMode,
      loading: _loading,
    );
  }

  void _onTasks(Map<Category, List<Task>> tasks) {
    _tasks = tasks;
    _loading = false;
    state = _compute();

    if (tasks.isEmpty && !_seeding) {
      _seeding = true;
      _addDefaultCategory().whenComplete(() => _seeding = false);
    }
  }

  Future<void> _addDefaultCategory() {
    return _repo.upsertCategory(const Category(name: 'Misc', color: 'gray'));
  }

  // --- Actions -------------------------------------------------------------

  Future<void> upsertTask(Task task) async {
    // Completing a task clears its reminder, matching the original.
    final toSave = task.status ? task.copyWith(clearReminder: true) : task;
    final id = await _repo.upsertTask(toSave);
    final saved = toSave.copyWith(id: id);
    if (ref.read(settingsControllerProvider).notificationsEnabled) {
      await _notifications.scheduleTask(saved);
    } else {
      await _notifications.cancelTask(saved.id);
    }
  }

  Future<void> deleteTask(Task task) async {
    await _notifications.cancelTask(task.id);
    await _repo.deleteTask(task);
  }

  Future<void> deleteCompletedTasks() async {
    for (final task in _completed) {
      await _notifications.cancelTask(task.id);
      await _repo.deleteTask(task);
    }
  }

  void changeCategory(Category category) {
    _currentCategoryId = category.id;
    _editMode = false; // leaving reorder mode when switching category
    state = _compute();
  }

  void setEditMode(bool value) {
    _editMode = value;
    state = _compute();
  }

  Future<void> addCategory(Category category) => _repo.upsertCategory(category);

  Future<void> updateCategory(Category category) =>
      _repo.upsertCategory(category);

  Future<void> deleteCategory(Category category) async {
    if (_currentCategoryId == category.id) {
      final remaining = _tasks.keys.where((c) => c.id != category.id);
      _currentCategoryId = remaining.isNotEmpty ? remaining.first.id : null;
    }
    // The tasks are removed by the cascade; cancel their reminders first.
    for (final task in _tasks[category] ?? const <Task>[]) {
      await _notifications.cancelTask(task.id);
    }
    await _repo.deleteCategory(category);
  }

  /// Persist a new ordering of tasks: [ordered] is the full list in display
  /// order; each task's index is set to its position.
  Future<void> reorderTasks(List<Task> ordered) async {
    for (var i = 0; i < ordered.length; i++) {
      await _repo.updateTaskIndexById(ordered[i].id, i);
    }
  }

  Future<void> reorderCategories(List<Category> ordered) async {
    for (var i = 0; i < ordered.length; i++) {
      await _repo.upsertCategory(ordered[i].copyWith(index: i));
    }
  }
}
