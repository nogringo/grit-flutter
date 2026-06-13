import 'package:flutter/foundation.dart';

/// Task category. Ported from core/tasks/Category.kt.
/// [color] mirrors the original (currently unused) color identifier.
@immutable
class Category {
  const Category({
    this.id = 0,
    required this.name,
    this.index = 0,
    this.color = 'gray',
  });

  final int id;
  final String name;
  final int index;
  final String color;

  Category copyWith({int? id, String? name, int? index, String? color}) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      index: index ?? this.index,
      color: color ?? this.color,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category &&
          other.id == id &&
          other.name == name &&
          other.index == index &&
          other.color == color;

  @override
  int get hashCode => Object.hash(id, name, index, color);
}
