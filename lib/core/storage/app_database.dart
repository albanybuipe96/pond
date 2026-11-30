import 'package:path/path.dart' as p;
import 'package:pond/core/result/result.dart';
import 'package:pond/core/storage/migration.dart';
import 'package:pond/core/storage/storage_guard.dart';
import 'package:sqflite/sqflite.dart';

/// The single sqflite database. It knows nothing about any feature; tables
/// arrive through the migrations it is given.
class AppDatabase {
  AppDatabase._(this.db);

  /// Datasources run their queries on this.
  final Database db;

  static Future<Result<AppDatabase>> open({
    required String name,
    required List<Migration> migrations,
  }) =>
      guardStorage(() async {
        final sorted = [...migrations]..sort(
            (a, b) => a.version.compareTo(b.version),
          );
        assert(
          sorted.map((m) => m.version).toSet().length == sorted.length,
          'Migration versions must be unique across features.',
        );

        final target = sorted.isEmpty ? 1 : sorted.last.version;
        final path = p.join(await getDatabasesPath(), name);

        final db = await openDatabase(
          path,
          version: target,
          onCreate: (db, _) => _apply(db, sorted, from: 0, to: target),
          onUpgrade: (db, from, to) => _apply(db, sorted, from: from, to: to),
        );
        return AppDatabase._(db);
      });

  /// Runs every migration with from < version <= to, in order.
  static Future<void> _apply(
    Database db,
    List<Migration> sorted, {
    required int from,
    required int to,
  }) async {
    for (final migration in sorted) {
      if (migration.version > from && migration.version <= to) {
        for (final sql in migration.statements) {
          await db.execute(sql);
        }
      }
    }
  }

  Future<void> close() => db.close();
}
