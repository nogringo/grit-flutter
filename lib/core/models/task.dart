import 'package:flutter/foundation.dart';

/// Domain model for a task. Ported from core/tasks/Task.kt.
@immutable
class Task {
  const Task({
    this.id = 0,
    required this.categoryId,
    required this.title,
    this.index = 0,
    this.status = false,
    this.reminder,
  });

  final int id;
  final int categoryId;
  final String title;
  final int index;

  /// Completion status.
  final bool status;

  /// Optional reminder date/time.
  final DateTime? reminder;

  Task copyWith({
    int? id,
    int? categoryId,
    String? title,
    int? index,
    bool? status,
    DateTime? reminder,
    bool clearReminder = false,
  }) {
    return Task(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      index: index ?? this.index,
      status: status ?? this.status,
      reminder: clearReminder ? null : (reminder ?? this.reminder),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Task &&
          other.id == id &&
          other.categoryId == categoryId &&
          other.title == title &&
          other.index == index &&
          other.status == status &&
          other.reminder == reminder;

  @override
  int get hashCode =>
      Object.hash(id, categoryId, title, index, status, reminder);
}
