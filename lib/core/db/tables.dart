import 'package:drift/drift.dart';

/// Converts a [Set] of weekday numbers (Mon = 1 .. Sun = 7) to/from a CSV
/// string for storage, mirroring how the original app persisted habit days.
class WeekdaySetConverter extends TypeConverter<Set<int>, String> {
  const WeekdaySetConverter();

  @override
  Set<int> fromSql(String fromDb) {
    if (fromDb.isEmpty) return <int>{};
    return fromDb.split(',').map(int.parse).toSet();
  }

  @override
  String toSql(Set<int> value) {
    final sorted = value.toList()..sort();
    return sorted.join(',');
  }
}

@DataClassName('CategoryRow')
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get orderIndex => integer().withDefault(const Constant(0))();
  TextColumn get color => text().withDefault(const Constant('gray'))();
}

@DataClassName('TaskRow')
class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId =>
      integer().references(Categories, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  IntColumn get orderIndex => integer().withDefault(const Constant(0))();
  BoolColumn get status => boolean().withDefault(const Constant(false))();
  DateTimeColumn get reminder => dateTime().nullable()();
}

@DataClassName('HabitRow')
class Habits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  DateTimeColumn get time => dateTime()();
  TextColumn get days => text().map(const WeekdaySetConverter())();
  IntColumn get orderIndex => integer().withDefault(const Constant(0))();
  BoolColumn get reminder => boolean().withDefault(const Constant(false))();
}

@DataClassName('HabitStatusRow')
class HabitStatuses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get habitId =>
      integer().references(Habits, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get date => dateTime()();
}
