import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grit_flutter/core/db/database.dart';
import 'package:grit_flutter/core/models/category.dart';
import 'package:grit_flutter/core/models/habit.dart';
import 'package:grit_flutter/core/models/habit_status.dart';
import 'package:grit_flutter/core/models/task.dart';
import 'package:grit_flutter/features/habits/habits_repository.dart';
import 'package:grit_flutter/features/settings/backup/backup_repository.dart';
import 'package:grit_flutter/features/tasks/tasks_repository.dart';

void main() {
  test('export then import reproduces the data in a fresh database', () async {
    final source = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(source.close);

    final srcTasks = TasksRepository(source);
    final srcHabits = HabitsRepository(source);

    final catId = await srcTasks.upsertCategory(const Category(name: 'Work'));
    await srcTasks.upsertTask(
      Task(categoryId: catId, title: 'Write report', index: 0),
    );
    await srcHabits.upsertHabit(
      Habit(
        title: 'Run',
        description: 'Morning run',
        time: DateTime(2026, 1, 1, 7, 30),
        days: const {1, 3, 5},
        index: 0,
        reminder: true,
      ),
    );
    final habitId = (await srcHabits.getHabits()).single.id;
    await srcHabits.insertHabitStatus(
      HabitStatus(habitId: habitId, date: DateTime(2026, 6, 1)),
    );

    final json = await BackupRepository(source).exportJson();

    // Restore into a fresh database.
    final target = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(target.close);
    final result = await BackupRepository(target).importJson(json);
    expect(result, RestoreResult.success);

    final tgtTasks = TasksRepository(target);
    final tgtHabits = HabitsRepository(target);

    final categories = await tgtTasks.getCategories();
    expect(categories.single.name, 'Work');

    final tasks = await tgtTasks.getTasks();
    expect(tasks.single.title, 'Write report');
    expect(tasks.single.categoryId, catId);

    final habits = await tgtHabits.getHabits();
    expect(habits.single.title, 'Run');
    expect(habits.single.days, {1, 3, 5});
    expect(habits.single.reminder, isTrue);

    final statuses = await tgtHabits.watchStatuses().first;
    expect(statuses.single.date, DateTime(2026, 6, 1));
    expect(statuses.single.habitId, habitId);
  });

  test('importing an invalid file reports invalidFile', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final result = await BackupRepository(db).importJson('not json {');
    expect(result, RestoreResult.invalidFile);
  });

  test(
    'importing a mismatched schema version reports schemaMismatch',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final result = await BackupRepository(
        db,
      ).importJson('{"tasksSchemaVersion": 4, "habitsSchemaVersion": 4}');
      expect(result, RestoreResult.schemaMismatch);
    },
  );
}
