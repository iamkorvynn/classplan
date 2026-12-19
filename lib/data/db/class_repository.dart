import 'package:sqflite/sqflite.dart';

import '../models/class_session.dart';
import 'database_helper.dart';
import 'database_schema.dart';

/// Storage abstraction for class sessions (enables SQLite + in-memory test fakes).
abstract class ClassRepository {
  Future<List<ClassSession>> getAll();
  Future<ClassSession> insert(ClassSession session);
  Future<void> update(ClassSession session);
  Future<void> deleteById(int id);
  Future<void> deleteAll();
}

/// Real SQLite implementation backed by `sqflite`.
class SqliteClassRepository implements ClassRepository {
  SqliteClassRepository(this._helper);

  final DatabaseHelper _helper;

  @override
  Future<List<ClassSession>> getAll() async {
    final db = await _helper.database;
    final rows = await db.query(
      DatabaseSchema.classesTable,
      orderBy: 'day_of_week ASC, start_minutes ASC, subject ASC',
    );
    return rows.map(ClassSession.fromMap).toList(growable: false);
  }

  @override
  Future<ClassSession> insert(ClassSession session) async {
    final db = await _helper.database;
    final id = await db.insert(
      DatabaseSchema.classesTable,
      session.toMap(includeId: session.id != null),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return session.copyWith(id: id);
  }

  @override
  Future<void> update(ClassSession session) async {
    final id = session.id;
    if (id == null) {
      throw ArgumentError('Cannot update ClassSession without an id.');
    }
    final db = await _helper.database;
    await db.update(
      DatabaseSchema.classesTable,
      session.toMap(includeId: false),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> deleteById(int id) async {
    final db = await _helper.database;
    await db.delete(
      DatabaseSchema.classesTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> deleteAll() async {
    final db = await _helper.database;
    await db.delete(DatabaseSchema.classesTable);
  }
}

/// Lightweight in-memory repository used in widget and controller unit tests.
class InMemoryClassRepository implements ClassRepository {
  InMemoryClassRepository([Iterable<ClassSession> initial = const []]) {
    for (final session in initial) {
      final assignedId = session.id ?? _nextId++;
      if (assignedId >= _nextId) _nextId = assignedId + 1;
      _items[assignedId] = session.copyWith(id: assignedId);
    }
  }

  final Map<int, ClassSession> _items = {};
  int _nextId = 1;

  @override
  Future<List<ClassSession>> getAll() async {
    final list = _items.values.toList()
      ..sort((a, b) {
        final byDay = a.dayOfWeek.isoValue.compareTo(b.dayOfWeek.isoValue);
        if (byDay != 0) return byDay;
        final byStart = a.startMinutes.compareTo(b.startMinutes);
        return byStart != 0
            ? byStart
            : a.subject.toLowerCase().compareTo(b.subject.toLowerCase());
      });
    return list;
  }

  @override
  Future<ClassSession> insert(ClassSession session) async {
    final assignedId = session.id ?? _nextId++;
    if (assignedId >= _nextId) _nextId = assignedId + 1;
    final stored = session.copyWith(id: assignedId);
    _items[assignedId] = stored;
    return stored;
  }

  @override
  Future<void> update(ClassSession session) async {
    final id = session.id;
    if (id == null) {
      throw ArgumentError('Cannot update ClassSession without an id.');
    }
    _items[id] = session;
  }

  @override
  Future<void> deleteById(int id) async {
    _items.remove(id);
  }

  @override
  Future<void> deleteAll() async {
    _items.clear();
  }
}
