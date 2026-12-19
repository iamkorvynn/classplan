import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/data/db/class_repository.dart';
import 'package:classplan/data/db/settings_repository.dart';
import 'package:classplan/data/models/app_settings.dart';
import 'package:classplan/data/models/class_session.dart';
import 'package:classplan/data/notifications/notification_service.dart';
import 'package:classplan/state/classplan_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fixtures.dart';

class _FailingClassRepo extends InMemoryClassRepository {
  @override
  Future<List<ClassSession>> getAll() async => throw Exception('db error');
}

void main() {
  group('ClassPlanController initialization', () {
    test('starts empty, initializes notifications, and syncs reminders', () async {
      final notifier = NoopNotificationService();
      final controller = await makeInitializedController(notifications: notifier);

      expect(controller.initialized, isTrue);
      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNull);
      expect(controller.sessions, isEmpty);
      expect(controller.subjects, isEmpty);
      expect(controller.stats.isEmpty, isTrue);
      expect(controller.clashReport.hasClashes, isFalse);
      expect(notifier.initCalls, 1);
      expect(notifier.syncCalls, 1);
    });

    test('sets errorMessage gracefully when repository load throws', () async {
      final controller = ClassPlanController(
        classRepository: _FailingClassRepo(),
        settingsRepository: InMemorySettingsRepository(),
        notificationService: NoopNotificationService(),
      );
      await controller.initialize();
      expect(controller.initialized, isFalse);
      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNotNull);

      controller.clearError();
      expect(controller.errorMessage, isNull);
    });
  });

  group('ClassPlanController CRUD and derived state', () {
    test('add, update, delete, restore recompute clashes, stats, and subjects', () async {
      final notifier = NoopNotificationService();
      final controller = await makeInitializedController(notifications: notifier);

      final a = await controller.addClass(
        makeSession(subject: 'Math', day: DayOfWeek.monday, start: 540, end: 630),
      );
      final b = await controller.addClass(
        makeSession(subject: 'Physics', day: DayOfWeek.monday, start: 600, end: 660),
      );

      expect(controller.sessions.length, 2);
      expect(controller.clashReport.clashCount, 1);
      expect(controller.stats.totalClasses, 2);
      expect(controller.subjects.length, 2);
      expect(notifier.lastSyncedSessions.length, 2);

      // Resolve clash by moving Physics
      await controller.updateClass(b.copyWith(startMinutes: 630, endMinutes: 690));
      expect(controller.clashReport.hasClashes, isFalse);

      // Delete returns snapshot for Undo
      final removed = await controller.deleteClass(a.id!);
      expect(removed?.subject, 'Math');
      expect(controller.sessions.length, 1);
      expect(await controller.deleteClass(9999), isNull);

      // Restore puts it back cleanly
      await controller.restoreClass(removed!);
      expect(controller.sessions.length, 2);

      // Clear all wipes data and cancels notifications
      await controller.clearAllClasses();
      expect(controller.sessions, isEmpty);
      expect(notifier.cancelAllCalls, 1);
    });

    test('sessionsForDay returns sorted subset for requested day', () async {
      final controller = await makeInitializedController(
        initialSessions: [
          makeSession(id: 1, subject: 'Late', day: DayOfWeek.wednesday, start: 720, end: 780),
          makeSession(id: 2, subject: 'Early', day: DayOfWeek.wednesday, start: 540, end: 600),
          makeSession(id: 3, subject: 'Other', day: DayOfWeek.friday, start: 540, end: 600),
        ],
      );
      expect(
        controller.sessionsForDay(DayOfWeek.wednesday).map((s) => s.subject),
        ['Early', 'Late'],
      );
      expect(controller.sessionsForDay(DayOfWeek.sunday), isEmpty);
    });
  });

  group('ClassPlanController UI and settings state', () {
    test('updates tab index and selected timetable day with deduped notifications', () async {
      final controller = await makeInitializedController();
      var notifyCount = 0;
      controller.addListener(() => notifyCount++);

      controller.setTabIndex(0);
      expect(notifyCount, 0);
      controller.setTabIndex(2);
      expect(controller.selectedTabIndex, 2);
      expect(notifyCount, 1);

      controller.setSelectedTimetableDay(DayOfWeek.friday);
      expect(controller.selectedTimetableDay, DayOfWeek.friday);
      controller.setSelectedTimetableDay(DayOfWeek.friday);
      expect(notifyCount, 2);
    });

    test('persists theme, accent, 24h, onboarding, and reminder preferences', () async {
      final notifier = NoopNotificationService()..permissionResult = false;
      final settingsRepo = InMemorySettingsRepository(const AppSettings());
      final controller = ClassPlanController(
        classRepository: InMemoryClassRepository(),
        settingsRepository: settingsRepo,
        notificationService: notifier,
      );
      await controller.initialize();

      await controller.updateThemeMode(ThemeMode.dark);
      await controller.updateAccentIndex(5);
      await controller.updateUse24HourFormat(true);
      await controller.updateReminderLeadMinutes(30);
      final granted = await controller.updateRemindersEnabled(true);
      expect(granted, isFalse);
      expect(notifier.permissionCalls, 1);

      await controller.completeOnboarding();
      expect(controller.settings.onboardingCompleted, isTrue);
      await controller.resetOnboarding();
      expect(controller.settings.onboardingCompleted, isFalse);

      final persisted = await settingsRepo.load();
      expect(persisted.themeMode, ThemeMode.dark);
      expect(persisted.accentIndex, 5);
      expect(persisted.use24HourFormat, isTrue);
      expect(persisted.reminderLeadMinutes, 30);
    });
  });
}
