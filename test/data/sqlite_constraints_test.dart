import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/data/db/class_repository.dart';
import 'package:classplan/data/db/database_helper.dart';
import 'package:classplan/data/db/database_schema.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/test_fixtures.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late DatabaseHelper helper;
  late SqliteClassRepository repo;

  setUp(() {
    helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      overridePath: inMemoryDatabasePath,
    );
    repo = SqliteClassRepository(helper);
  });

  tearDown(() async {
    await helper.close();
  });

  group('SQLite schema constraints', () {
    test('rejects day_of_week outside 1..7', () async {
      final db = await helper.database;
      expect(
        () => db.insert(DatabaseSchema.classesTable, {
          'subject': 'Bad',
          'day_of_week': 0,
          'start_minutes': 540,
          'end_minutes': 600,
        }),
        throwsException,
      );
      expect(
        () => db.insert(DatabaseSchema.classesTable, {
          'subject': 'Bad',
          'day_of_week': 8,
          'start_minutes': 540,
          'end_minutes': 600,
        }),
        throwsException,
      );
    });

    test('rejects end_minutes <= start_minutes and out-of-day bounds', () async {
      final db = await helper.database;
      expect(
        () => db.insert(DatabaseSchema.classesTable, {
          'subject': 'Bad',
          'day_of_week': 1,
          'start_minutes': 600,
          'end_minutes': 600,
        }),
        throwsException,
      );
      expect(
        () => db.insert(DatabaseSchema.classesTable, {
          'subject': 'Bad',
          'day_of_week': 1,
          'start_minutes': -5,
          'end_minutes': 60,
        }),
        throwsException,
      );
      expect(
        () => db.insert(DatabaseSchema.classesTable, {
          'subject': 'Bad',
          'day_of_week': 1,
          'start_minutes': 1380,
          'end_minutes': 1441,
        }),
        throwsException,
      );
    });

    test('preserves unicode, quotes, and newlines safely', () async {
      const subject = 'Économie & 日本語 "101"';
      const notes = "Line 1\nLine 2 'quoted'";
      await repo.insert(
        makeSession(subject: subject, notes: notes, teacher: 'Dr. Müller'),
      );
      final loaded = (await repo.getAll()).single;
      expect(loaded.subject, subject);
      expect(loaded.notes, notes);
      expect(loaded.teacher, 'Dr. Müller');
    });

    test('handles 100 sessions ordered accurately across the full week', () async {
      for (var i = 0; i < 100; i++) {
        await repo.insert(
          makeSession(
            subject: 'Course $i',
            day: DayOfWeek.values[i % 7],
            start: 480 + (i % 8) * 60,
            end: 540 + (i % 8) * 60,
          ),
        );
      }
      final all = await repo.getAll();
      expect(all.length, 100);
      for (var i = 1; i < all.length; i++) {
        final prev = all[i - 1];
        final curr = all[i];
        expect(
          curr.dayOfWeek.isoValue >= prev.dayOfWeek.isoValue,
          isTrue,
        );
        if (curr.dayOfWeek == prev.dayOfWeek) {
          expect(curr.startMinutes >= prev.startMinutes, isTrue);
        }
      }
    });

    test('DatabaseHelper.close reopens cleanly on next access', () async {
      await repo.insert(makeSession(subject: 'PersistCheck'));
      await helper.close();
      final db = await helper.database;
      expect(db.isOpen, isTrue);
    });
  });
}
