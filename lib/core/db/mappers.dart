import '../models/category.dart';
import '../models/habit.dart';
import '../models/habit_status.dart';
import '../models/task.dart';
import 'database.dart';

/// Mapping helpers between Drift row classes and pure domain models.

extension CategoryRowMapper on CategoryRow {
  Category toModel() =>
      Category(id: id, name: name, index: orderIndex, color: color);
}

extension TaskRowMapper on TaskRow {
  Task toModel() => Task(
    id: id,
    categoryId: categoryId,
    title: title,
    index: orderIndex,
    status: status,
    reminder: reminder,
  );
}

extension HabitRowMapper on HabitRow {
  Habit toModel() => Habit(
    id: id,
    title: title,
    description: description,
    time: time,
    days: days,
    index: orderIndex,
    reminder: reminder,
  );
}

extension HabitStatusRowMapper on HabitStatusRow {
  HabitStatus toModel() => HabitStatus(id: id, habitId: habitId, date: date);
}
