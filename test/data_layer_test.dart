import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grit_flutter/core/db/database.dart';
import 'package:grit_flutter/core/models/category.dart';
import 'package:grit_flutter/core/models/habit.dart';
import 'package:grit_flutter/core/models/habit_status.dart';
import 'package:grit_flutter/core/models/task.dart';
import 'package:grit_flutter/features/habits/habits_repository.dart';
import 'package:grit_flutter/features/tasks/tasks_repository.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('TasksRepository', () {
    test('upserts categories and tasks, groups by category', () async {
      final repo = TasksRepository(db);
      final catId = await repo.upsertCategory(const Category(name: 'Work'));
      await repo.upsertTask(Task(categoryId: catId, title: 'Write report'));
      await repo.upsertTask(
        Task(categoryId: catId, title: 'Done task', status: true),
      );

      final grouped = await repo.watchTasksByCategory().first;
      final entry = grouped.entries.firstWhere((e) => e.key.id == catId);
      expect(entry.key.name, 'Work');
      // Completed tasks are excluded from the per-category list.
      expect(entry.value.length, 1);
      expect(entry.value.single.title, 'Write report');

      final completed = await repo.watchCompletedTasks().first;
      expect(completed.length, 1);
      expect(completed.single.title, 'Done task');
    });

    test('deleting a category cascades to its tasks', () async {
      final repo = TasksRepository(db);
      final catId = await repo.upsertCategory(const Category(name: 'Temp'));
      await repo.upsertTask(Task(categoryId: catId, title: 'x'));

      await repo.deleteCategory(Category(id: catId, name: 'Temp'));

      expect(await repo.getCategories(), isEmpty);
      expect(await repo.getTasks(), isEmpty);
    });
  });

  group('HabitsRepository', () {
    test('persists habit with weekday set and toggles statuses', () async {
      final repo = HabitsRepository(db);
      await repo.upsertHabit(
        Habit(
          title: 'Run',
          description: 'Morning run',
          time: DateTime(2026, 1, 1, 7, 30),
          days: const {1, 3, 5},
          index: 0,
          reminder: true,
        ),
      );

      final habits = await repo.getHabits();
      expect(habits.length, 1);
      expect(habits.single.days, {1, 3, 5});
      expect(habits.single.title, 'Run');

      final id = habits.single.id;
      final day = DateTime(2026, 6, 1);
      await repo.insertHabitStatus(HabitStatus(habitId: id, date: day));
      var statuses = await repo.watchStatuses().first;
      expect(statuses.length, 1);
      expect(statuses.single.date, day);

      await repo.deleteHabitStatus(id, day);
      statuses = await repo.watchStatuses().first;
      expect(statuses, isEmpty);
    });

    test('deleting a habit cascades to its statuses', () async {
      final repo = HabitsRepository(db);
      await repo.upsertHabit(
        Habit(
          title: 'Read',
          description: '',
          time: DateTime(2026, 1, 1, 21, 0),
          days: const {1, 2, 3, 4, 5, 6, 7},
          index: 0,
          reminder: false,
        ),
      );
      final id = (await repo.getHabits()).single.id;
      await repo.insertHabitStatus(
        HabitStatus(habitId: id, date: DateTime(2026, 6, 1)),
      );

      await repo.deleteHabit(id);

      expect(await repo.getHabits(), isEmpty);
      expect(await repo.watchStatuses().first, isEmpty);
    });
  });
}
