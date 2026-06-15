import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/database.dart';
import '../../core/db/mappers.dart';
import '../../core/models/category.dart';
import '../../core/models/task.dart';
import '../../core/providers.dart';

final tasksRepositoryProvider = Provider<TasksRepository>(
  (ref) => TasksRepository(ref.watch(databaseProvider)),
);

/// Data access for tasks and categories. Ported from TaskRepo + the Android
/// repository implementation.
class TasksRepository {
  TasksRepository(this._db);

  final AppDatabase _db;

  /// Reactive map of category -> its tasks (ordered by task index), with
  /// categories ordered by their index. Completed tasks are excluded here
  /// (they surface through [watchCompletedTasks]), matching the original.
  Stream<Map<Category, List<Task>>> watchTasksByCategory() {
    final categoriesStream = (_db.select(
      _db.categories,
    )..orderBy([(c) => OrderingTerm.asc(c.orderIndex)])).watch();
    final tasksStream = (_db.select(
      _db.tasks,
    )..orderBy([(t) => OrderingTerm.asc(t.orderIndex)])).watch();

    return Rx.combine2(categoriesStream, tasksStream, (cats, tasks) {
      final result = <Category, List<Task>>{};
      for (final c in cats) {
        final category = c.toModel();
        result[category] = tasks
            .where((t) => t.categoryId == c.id && !t.status)
            .map((t) => t.toModel())
            .toList();
      }
      return result;
    });
  }

  Stream<List<Task>> watchCompletedTasks() {
    return (_db.select(_db.tasks)
          ..where((t) => t.status.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .watch()
        .map((rows) => rows.map((r) => r.toModel()).toList());
  }

  Future<List<Task>> getTasks() async {
    final rows = await _db.select(_db.tasks).get();
    return rows.map((r) => r.toModel()).toList();
  }

  Future<List<Category>> getCategories() async {
    final rows = await _db.select(_db.categories).get();
    return rows.map((r) => r.toModel()).toList();
  }

  Future<void> updateTaskIndexById(int id, int index) {
    return (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(orderIndex: Value(index)),
    );
  }

  /// Inserts or updates [task], returning its row id (the generated id for a
  /// new task, or the existing id otherwise).
  Future<int> upsertTask(Task task) async {
    final companion = TasksCompanion(
      id: task.id == 0 ? const Value.absent() : Value(task.id),
      categoryId: Value(task.categoryId),
      title: Value(task.title),
      orderIndex: Value(task.index),
      status: Value(task.status),
      reminder: Value(task.reminder),
    );
    final rowId = await _db.into(_db.tasks).insertOnConflictUpdate(companion);
    return task.id == 0 ? rowId : task.id;
  }

  Future<void> deleteTask(Task task) {
    return (_db.delete(_db.tasks)..where((t) => t.id.equals(task.id))).go();
  }

  Future<void> deleteAllTasks() => _db.delete(_db.tasks).go();

  Future<int> upsertCategory(Category category) {
    final companion = CategoriesCompanion(
      id: category.id == 0 ? const Value.absent() : Value(category.id),
      name: Value(category.name),
      orderIndex: Value(category.index),
      color: Value(category.color),
    );
    return _db.into(_db.categories).insertOnConflictUpdate(companion);
  }

  Future<void> deleteCategory(Category category) {
    // Tasks are removed by the ON DELETE CASCADE foreign key.
    return (_db.delete(
      _db.categories,
    )..where((c) => c.id.equals(category.id))).go();
  }
}

/// Tiny stream combinator to avoid pulling in rxdart for one use.
class Rx {
  static Stream<R> combine2<A, B, R>(
    Stream<A> a,
    Stream<B> b,
    R Function(A, B) combiner,
  ) {
    late A latestA;
    late B latestB;
    var hasA = false;
    var hasB = false;
    final controller = StreamController<R>();
    void emit() {
      if (hasA && hasB) controller.add(combiner(latestA, latestB));
    }

    final subA = a.listen((v) {
      latestA = v;
      hasA = true;
      emit();
    }, onError: controller.addError);
    final subB = b.listen((v) {
      latestB = v;
      hasB = true;
      emit();
    }, onError: controller.addError);

    controller.onCancel = () async {
      await subA.cancel();
      await subB.cancel();
    };
    return controller.stream;
  }
}
