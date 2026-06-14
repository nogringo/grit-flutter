import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/database.dart';
import '../../../core/providers.dart';

/// Outcome of a restore attempt. Mirrors Grit's RestoreResult.
enum RestoreResult { success, invalidFile, schemaMismatch }

final backupRepositoryProvider = Provider<BackupRepository>(
  (ref) => BackupRepository(ref.watch(databaseProvider)),
);

/// Exports/imports the database in a format **byte-compatible with the original
/// Grit Android app** so backups can move between the two apps.
///
/// Mirrors Grit's `ExportSchema` exactly:
/// - top-level `tasksSchemaVersion` / `habitsSchemaVersion` (both must equal 5),
///   `habits`, `habitStatus` (singular), `tasks`, `categories`;
/// - habit `time`: epoch milliseconds; habit `days`: CSV of weekday names
///   ("MONDAY,WEDNESDAY,..."); habit `reminder`: bool;
/// - habit status `date`: epoch days; task `reminder`: epoch seconds (nullable).
class BackupRepository {
  BackupRepository(this._db);

  final AppDatabase _db;

  /// Grit's Room schema versions (`TaskDatabase`/`HabitDatabase.SCHEMA_VERSION`).
  static const _tasksSchemaVersion = 5;
  static const _habitsSchemaVersion = 5;

  static const _weekdayNames = [
    'MONDAY',
    'TUESDAY',
    'WEDNESDAY',
    'THURSDAY',
    'FRIDAY',
    'SATURDAY',
    'SUNDAY',
  ];

  static const _millisPerDay = Duration.millisecondsPerDay;

  String _daysToCsv(Set<int> days) {
    final sorted = days.toList()..sort();
    return sorted.map((d) => _weekdayNames[d - 1]).join(',');
  }

  Set<int> _daysFromCsv(String value) {
    if (value.trim().isEmpty) return <int>{};
    return value
        .split(',')
        .map((name) => _weekdayNames.indexOf(name.trim()) + 1)
        .where((d) => d >= 1)
        .toSet();
  }

  /// Calendar date -> days since the Unix epoch (timezone independent),
  /// matching kotlinx's LocalDate.toEpochDays().
  int _toEpochDays(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
      _millisPerDay;

  DateTime _fromEpochDays(int days) {
    final utc = DateTime.fromMillisecondsSinceEpoch(
      days * _millisPerDay,
      isUtc: true,
    );
    return DateTime(utc.year, utc.month, utc.day);
  }

  Future<String> exportJson() async {
    final categories = await _db.select(_db.categories).get();
    final tasks = await _db.select(_db.tasks).get();
    final habits = await _db.select(_db.habits).get();
    final statuses = await _db.select(_db.habitStatuses).get();

    final map = {
      'tasksSchemaVersion': _tasksSchemaVersion,
      'habitsSchemaVersion': _habitsSchemaVersion,
      'habits': [
        for (final h in habits)
          {
            'id': h.id,
            'title': h.title,
            'description': h.description,
            'index': h.orderIndex,
            'time': h.time.millisecondsSinceEpoch,
            'days': _daysToCsv(h.days),
            'reminder': h.reminder,
          },
      ],
      'habitStatus': [
        for (final s in statuses)
          {'id': s.id, 'habitId': s.habitId, 'date': _toEpochDays(s.date)},
      ],
      'tasks': [
        for (final t in tasks)
          {
            'id': t.id,
            'categoryId': t.categoryId,
            'title': t.title,
            'status': t.status,
            'index': t.orderIndex,
            'reminder': t.reminder == null
                ? null
                : t.reminder!.millisecondsSinceEpoch ~/ 1000,
          },
      ],
      'categories': [
        for (final c in categories)
          {'id': c.id, 'name': c.name, 'index': c.orderIndex, 'color': c.color},
      ],
    };

    return const JsonEncoder.withIndent('  ').convert(map);
  }

  Future<RestoreResult> importJson(String jsonStr) async {
    final Map<String, dynamic> map;
    try {
      map = jsonDecode(jsonStr) as Map<String, dynamic>;
    } catch (_) {
      return RestoreResult.invalidFile;
    }

    if (map['tasksSchemaVersion'] != _tasksSchemaVersion ||
        map['habitsSchemaVersion'] != _habitsSchemaVersion) {
      return RestoreResult.schemaMismatch;
    }

    try {
      await _db.transaction(() async {
        // Categories before tasks, habits before statuses (foreign keys).
        for (final c in (map['categories'] as List? ?? const [])) {
          await _db
              .into(_db.categories)
              .insertOnConflictUpdate(
                CategoriesCompanion(
                  id: Value(c['id'] as int),
                  name: Value(c['name'] as String),
                  orderIndex: Value(c['index'] as int? ?? 0),
                  color: Value(c['color'] as String? ?? 'gray'),
                ),
              );
        }
        for (final t in (map['tasks'] as List? ?? const [])) {
          final reminder = t['reminder'] as int?;
          await _db
              .into(_db.tasks)
              .insertOnConflictUpdate(
                TasksCompanion(
                  id: Value(t['id'] as int),
                  categoryId: Value(t['categoryId'] as int),
                  title: Value(t['title'] as String),
                  status: Value(t['status'] as bool? ?? false),
                  orderIndex: Value(t['index'] as int? ?? 0),
                  reminder: Value(
                    reminder == null
                        ? null
                        : DateTime.fromMillisecondsSinceEpoch(reminder * 1000),
                  ),
                ),
              );
        }
        for (final h in (map['habits'] as List? ?? const [])) {
          await _db
              .into(_db.habits)
              .insertOnConflictUpdate(
                HabitsCompanion(
                  id: Value(h['id'] as int),
                  title: Value(h['title'] as String),
                  description: Value(h['description'] as String? ?? ''),
                  time: Value(
                    DateTime.fromMillisecondsSinceEpoch(h['time'] as int),
                  ),
                  days: Value(_daysFromCsv(h['days'] as String? ?? '')),
                  orderIndex: Value(h['index'] as int? ?? 0),
                  reminder: Value(h['reminder'] as bool? ?? false),
                ),
              );
        }
        for (final s in (map['habitStatus'] as List? ?? const [])) {
          await _db
              .into(_db.habitStatuses)
              .insertOnConflictUpdate(
                HabitStatusesCompanion(
                  id: Value(s['id'] as int),
                  habitId: Value(s['habitId'] as int),
                  date: Value(_fromEpochDays(s['date'] as int)),
                ),
              );
        }
      });
      return RestoreResult.success;
    } catch (_) {
      return RestoreResult.invalidFile;
    }
  }
}
