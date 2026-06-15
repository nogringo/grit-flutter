import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/database.dart';
import '../../core/db/mappers.dart';
import '../../core/models/habit.dart';
import '../../core/models/habit_status.dart';
import '../../core/providers.dart';
import '../../core/time/time_utils.dart';

final habitsRepositoryProvider = Provider<HabitsRepository>(
  (ref) => HabitsRepository(ref.watch(databaseProvider)),
);

/// Data access for habits and their completion statuses. Ported from HabitRepo.
class HabitsRepository {
  HabitsRepository(this._db);

  final AppDatabase _db;

  Stream<List<Habit>> watchHabits() {
    return (_db.select(_db.habits)
          ..orderBy([(h) => OrderingTerm.asc(h.orderIndex)]))
        .watch()
        .map((rows) => rows.map((r) => r.toModel()).toList());
  }

  Stream<List<HabitStatus>> watchStatuses() {
    return _db
        .select(_db.habitStatuses)
        .watch()
        .map((rows) => rows.map((r) => r.toModel()).toList());
  }

  Future<List<Habit>> getHabits() async {
    final rows = await (_db.select(
      _db.habits,
    )..orderBy([(h) => OrderingTerm.asc(h.orderIndex)])).get();
    return rows.map((r) => r.toModel()).toList();
  }

  /// Inserts or updates [habit], returning its row id (the generated id for a
  /// new habit, or the existing id otherwise).
  Future<int> upsertHabit(Habit habit) async {
    final companion = HabitsCompanion(
      id: habit.id == 0 ? const Value.absent() : Value(habit.id),
      title: Value(habit.title),
      description: Value(habit.description),
      time: Value(habit.time),
      days: Value(habit.days),
      orderIndex: Value(habit.index),
      reminder: Value(habit.reminder),
    );
    final rowId = await _db
        .into(_db.habits)
        .insertOnConflictUpdate(companion);
    return habit.id == 0 ? rowId : habit.id;
  }

  Future<void> deleteHabit(int habitId) {
    // Statuses are removed by the ON DELETE CASCADE foreign key.
    return (_db.delete(_db.habits)..where((h) => h.id.equals(habitId))).go();
  }

  Future<void> insertHabitStatus(HabitStatus status) {
    return _db
        .into(_db.habitStatuses)
        .insert(
          HabitStatusesCompanion(
            habitId: Value(status.habitId),
            date: Value(dateOnly(status.date)),
          ),
        );
  }

  Future<void> deleteHabitStatus(int habitId, DateTime date) {
    final day = dateOnly(date);
    return (_db.delete(
      _db.habitStatuses,
    )..where((s) => s.habitId.equals(habitId) & s.date.equals(day))).go();
  }
}
