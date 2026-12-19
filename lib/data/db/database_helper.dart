import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';
import 'database_schema.dart';

/// Manages the local SQLite database lifecycle for ClassPlan.
/// Never inserts seed, demo, or sample rows.
class DatabaseHelper {
  DatabaseHelper({DatabaseFactory? factory, String? overridePath})
    : this._(factory, overridePath);

  DatabaseHelper._(this._factory, this._overridePath);

  final DatabaseFactory? _factory;
  final String? _overridePath;
  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) return existing;

    final factory = _factory ?? databaseFactory;
    final String path;
    if (_overridePath != null) {
      path = _overridePath;
    } else {
      final dbDir = await factory.getDatabasesPath();
      path = p.join(dbDir, AppConstants.databaseName);
    }

    _database = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: DatabaseSchema.version,
        onCreate: (db, version) async {
          for (final statement in DatabaseSchema.createStatements) {
            await db.execute(statement);
          }
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          // Future migrations will be applied incrementally here.
        },
      ),
    );
    return _database!;
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    if (db != null && db.isOpen) {
      await db.close();
    }
  }
}
