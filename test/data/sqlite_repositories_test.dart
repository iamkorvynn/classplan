import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/data/db/class_repository.dart';
import 'package:classplan/data/db/database_helper.dart';
import 'package:classplan/data/db/settings_repository.dart';
import 'package:classplan/data/models/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../helpers/test_fixtures.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late DatabaseHelper helper;
  late SqliteClassRepository classRepo;
  late SqliteSettingsRepository settingsRepo;

  setUp(() {
    helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      overridePath: inMemoryDatabasePath,
    );
    classRepo = SqliteClassRepository(helper);
    settingsRepo = SqliteSettingsRepository(helper);
  });

  tearDown(() async {
    await helper.close();
  });

  group('SQLite initial state', () {
    test('classes table starts completely empty with zero seed rows', () async {
      final all = await classRepo.getAll();
      expect(all, isEmpty);
    });

    test('settings table returns default AppSettings when empty', () async {
      final settings = await settingsRepo.load();
      expect(settings, const AppSettings());
      expect(settings.onboardingCompleted, isFalse);
    });
  });

  group('SqliteClassRepository CRUD', () {
    test('inserts, reads, and orders sessions by day then start time', () async {
      final fri = await classRepo.insert(
        makeSession(subject: 'History', day: DayOfWeek.friday, start: 600, end: 660),
      );
      final monLate = await classRepo.insert(
        makeSession(subject: 'Math', day: DayOfWeek.monday, start: 720, end: 780),
      );
      final monEarly = await classRepo.insert(
        makeSession(subject: 'Bio', day: DayOfWeek.monday, start: 540, end: 600),
      );

      expect(fri.id, isNotNull);
      expect(monLate.id, isNotNull);
      expect(monEarly.id, isNotNull);

      final all = await classRepo.getAll();
      expect(all.map((s) => s.subject), ['Bio', 'Math', 'History']);
    });

    test('updates an existing row in SQLite', () async {
      final inserted = await classRepo.insert(makeSession(subject: 'Chem', room: 'A1'));
      final modified = inserted.copyWith(
        subject: 'Organic Chem',
        room: 'Lab C',
        reminderEnabled: false,
      );
      await classRepo.update(modified);

      final all = await classRepo.getAll();
      expect(all.single.subject, 'Organic Chem');
      expect(all.single.room, 'Lab C');
      expect(all.single.reminderEnabled, isFalse);
    });

    test('update throws ArgumentError when id is null', () async {
      expect(
        () => classRepo.update(makeSession(subject: 'NoId')),
        throwsArgumentError,
      );
    });

    test('deleteById removes only targeted row and allows re-insert with id', () async {
      final a = await classRepo.insert(makeSession(subject: 'Alpha'));
      final b = await classRepo.insert(makeSession(subject: 'Beta'));

      await classRepo.deleteById(a.id!);
      var all = await classRepo.getAll();
      expect(all.map((s) => s.id), [b.id]);

      await classRepo.insert(a);
      all = await classRepo.getAll();
      expect(all.length, 2);
      expect(all.any((s) => s.id == a.id && s.subject == 'Alpha'), isTrue);
    });

    test('deleteAll wipes all rows cleanly', () async {
      await classRepo.insert(makeSession(subject: 'A'));
      await classRepo.insert(makeSession(subject: 'B'));
      await classRepo.deleteAll();
      expect(await classRepo.getAll(), isEmpty);
    });
  });

  group('SqliteSettingsRepository persistence', () {
    test('saves and overwrites all preference keys accurately', () async {
      const first = AppSettings(
        themeMode: ThemeMode.dark,
        accentIndex: 3,
        remindersEnabled: false,
        reminderLeadMinutes: 20,
        onboardingCompleted: true,
        use24HourFormat: true,
      );
      await settingsRepo.save(first);
      expect(await settingsRepo.load(), first);

      const second = AppSettings(
        themeMode: ThemeMode.light,
        accentIndex: 7,
        remindersEnabled: true,
        reminderLeadMinutes: 5,
        onboardingCompleted: false,
        use24HourFormat: false,
      );
      await settingsRepo.save(second);
      expect(await settingsRepo.load(), second);
    });
  });
}
