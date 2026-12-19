import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../core/constants/app_constants.dart';
import '../models/class_session.dart';
import 'reminder_scheduler.dart';

/// Abstraction over local notification scheduling for testability.
abstract class NotificationService {
  Future<void> initialize();
  Future<bool> requestPermissions();
  Future<void> syncAllReminders({
    required List<ClassSession> sessions,
    required bool enabled,
    required int leadMinutes,
  });
  Future<void> cancelForSession(int sessionId);
  Future<void> cancelAll();
}

/// Real implementation backed by `flutter_local_notifications`.
class LocalNotificationService implements NotificationService {
  LocalNotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    try {
      tz_data.initializeTimeZones();
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
      );
      await _plugin.initialize(initSettings);
      _initialized = true;
    } catch (_) {
      // Gracefully keep app functional on unsupported platforms or test shells.
    }
  }

  @override
  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;
    await initialize();
    if (!_initialized) return false;
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final androidGranted = await android?.requestNotificationsPermission();

      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final iosGranted = await ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );

      return androidGranted ?? iosGranted ?? true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> syncAllReminders({
    required List<ClassSession> sessions,
    required bool enabled,
    required int leadMinutes,
  }) async {
    if (kIsWeb) return;
    await initialize();
    if (!_initialized) return;

    try {
      await _plugin.cancelAll();
      if (!enabled) return;

      final now = DateTime.now();
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          AppConstants.notificationChannelId,
          AppConstants.notificationChannelName,
          channelDescription: AppConstants.notificationChannelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      );

      for (final session in sessions) {
        if (!session.reminderEnabled || session.id == null) continue;
        final triggerLocal = ReminderScheduler.nextTriggerDateTime(
          session: session,
          leadMinutes: leadMinutes,
          now: now,
        );
        final tzTrigger = tz.TZDateTime.from(triggerLocal, tz.local);

        await _plugin.zonedSchedule(
          ReminderScheduler.notificationIdFor(session),
          ReminderScheduler.buildTitle(session, leadMinutes),
          ReminderScheduler.buildBody(session),
          tzTrigger,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      }
    } catch (_) {
      // Avoid crashing UI if notification permissions are revoked at runtime.
    }
  }

  @override
  Future<void> cancelForSession(int sessionId) async {
    if (kIsWeb || !_initialized) return;
    try {
      await _plugin.cancel(ReminderScheduler.notificationIdForValue(sessionId));
    } catch (_) {}
  }

  @override
  Future<void> cancelAll() async {
    if (kIsWeb || !_initialized) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}

/// Recording/no-op implementation used in unit and widget tests.
class NoopNotificationService implements NotificationService {
  int initCalls = 0;
  int permissionCalls = 0;
  int syncCalls = 0;
  int cancelAllCalls = 0;
  List<ClassSession> lastSyncedSessions = const [];
  bool lastEnabled = false;
  int lastLeadMinutes = 0;
  bool permissionResult = true;

  @override
  Future<void> initialize() async {
    initCalls++;
  }

  @override
  Future<bool> requestPermissions() async {
    permissionCalls++;
    return permissionResult;
  }

  @override
  Future<void> syncAllReminders({
    required List<ClassSession> sessions,
    required bool enabled,
    required int leadMinutes,
  }) async {
    syncCalls++;
    lastSyncedSessions = List.unmodifiable(sessions);
    lastEnabled = enabled;
    lastLeadMinutes = leadMinutes;
  }

  @override
  Future<void> cancelForSession(int sessionId) async {}

  @override
  Future<void> cancelAll() async {
    cancelAllCalls++;
    lastSyncedSessions = const [];
  }
}
