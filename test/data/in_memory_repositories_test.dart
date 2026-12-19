import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/data/db/class_repository.dart';
import 'package:classplan/data/db/settings_repository.dart';
import 'package:classplan/data/models/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('InMemoryClassRepository', () {
    test('starts empty when no initial sessions supplied', () async {
      final repo = InMemoryClassRepository();
      expect(await repo.getAll(), isEmpty);
    });

    test('assigns sequential ids and preserves explicit ids', () async {
      final repo = InMemoryClassRepository([
        makeSession(id: 5, subject: 'Existing'),
      ]);
      final added = await repo.insert(makeSession(subject: 'Next'));
      expect(added.id, 6);
      final all = await repo.getAll();
      expect(all.length, 2);
    });

    test('sorts results by day, start time, then subject', () async {
      final repo = InMemoryClassRepository([
        makeSession(id: 1, subject: 'Zulu', day: DayOfWeek.monday, start: 600, end: 660),
        makeSession(id: 2, subject: 'Alpha', day: DayOfWeek.monday, start: 600, end: 660),
        makeSession(id: 3, subject: 'Tue', day: DayOfWeek.tuesday, start: 540, end: 600),
        makeSession(id: 4, subject: 'Early', day: DayOfWeek.monday, start: 480, end: 540),
      ]);
      final all = await repo.getAll();
      expect(all.map((s) => s.subject), ['Early', 'Alpha', 'Zulu', 'Tue']);
    });

    test('update, deleteById, and deleteAll work accurately', () async {
      final repo = InMemoryClassRepository();
      final a = await repo.insert(makeSession(subject: 'A'));
      await repo.insert(makeSession(subject: 'B'));

      await repo.update(a.copyWith(subject: 'A2'));
      expect((await repo.getAll()).any((s) => s.subject == 'A2'), isTrue);

      await repo.deleteById(a.id!);
      expect((await repo.getAll()).map((s) => s.subject), ['B']);

      await repo.deleteAll();
      expect(await repo.getAll(), isEmpty);
    });

    test('update throws when session has no id', () async {
      final repo = InMemoryClassRepository();
      expect(() => repo.update(makeSession(subject: 'NoId')), throwsArgumentError);
    });
  });

  group('InMemorySettingsRepository', () {
    test('loads default and persists saved updates', () async {
      final repo = InMemorySettingsRepository();
      expect(await repo.load(), const AppSettings());

      const custom = AppSettings(themeMode: ThemeMode.dark, accentIndex: 2);
      await repo.save(custom);
      expect(await repo.load(), custom);
    });
  });
}
