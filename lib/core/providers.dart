import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'db/database.dart';

/// Single shared database instance for the whole app.
///
/// Overridden in [main] after the database has been created so the same
/// instance is reused everywhere (and can be swapped in tests).
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
