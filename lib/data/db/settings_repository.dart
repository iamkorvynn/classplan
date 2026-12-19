import 'package:sqflite/sqflite.dart';

import '../models/app_settings.dart';
import 'database_helper.dart';
import 'database_schema.dart';

/// Persistence abstraction for user preferences.
abstract class SettingsRepository {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}

/// Real SQLite key-value settings repository.
class SqliteSettingsRepository implements SettingsRepository {
  SqliteSettingsRepository(this._helper);

  final DatabaseHelper _helper;

  @override
  Future<AppSettings> load() async {
    final db = await _helper.database;
    final rows = await db.query(DatabaseSchema.settingsTable);
    final map = <String, String>{
      for (final row in rows)
        if (row['key'] is String && row['value'] is String)
          row['key']! as String: row['value']! as String,
    };
    return AppSettings.fromKeyValueMap(map);
  }

  @override
  Future<void> save(AppSettings settings) async {
    final db = await _helper.database;
    final batch = db.batch();
    for (final entry in settings.toKeyValueMap().entries) {
      batch.insert(
        DatabaseSchema.settingsTable,
        {'key': entry.key, 'value': entry.value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }
}

/// In-memory settings repository for unit and widget tests.
class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository([this._settings = const AppSettings()]);

  AppSettings _settings;

  @override
  Future<AppSettings> load() async => _settings;

  @override
  Future<void> save(AppSettings settings) async {
    _settings = settings;
  }
}
