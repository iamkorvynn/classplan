import 'package:classplan/core/constants/day_of_week.dart';
import 'package:classplan/core/motion/motion_config.dart';
import 'package:classplan/core/theme/app_theme.dart';
import 'package:classplan/data/db/class_repository.dart';
import 'package:classplan/data/db/settings_repository.dart';
import 'package:classplan/data/models/app_settings.dart';
import 'package:classplan/data/models/class_session.dart';
import 'package:classplan/data/notifications/notification_service.dart';
import 'package:classplan/state/app_scope.dart';
import 'package:classplan/state/classplan_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Builds a [ClassSession] with concise defaults for tests.
ClassSession makeSession({
  int? id,
  String subject = 'Algorithms',
  String teacher = 'Dr. Rao',
  String room = 'B-201',
  DayOfWeek day = DayOfWeek.monday,
  int start = 9 * 60,
  int end = 10 * 60,
  int colorIndex = 0,
  String notes = '',
  bool reminderEnabled = true,
}) {
  return ClassSession(
    id: id,
    subject: subject,
    teacher: teacher,
    room: room,
    dayOfWeek: day,
    startMinutes: start,
    endMinutes: end,
    colorIndex: colorIndex,
    notes: notes,
    reminderEnabled: reminderEnabled,
  );
}

/// Fixed reference clock: Wednesday, 16 Dec 2026 at 10:00 AM.
DateTime testClockWed1000() => DateTime(2026, 12, 16, 10, 0);

/// Creates a [ClassPlanController] backed by in-memory repos and a noop notifier.
Future<ClassPlanController> makeInitializedController({
  List<ClassSession> initialSessions = const [],
  AppSettings settings = const AppSettings(onboardingCompleted: true),
  DateTime Function()? clock,
  NoopNotificationService? notifications,
}) async {
  final controller = ClassPlanController(
    classRepository: InMemoryClassRepository(initialSessions),
    settingsRepository: InMemorySettingsRepository(settings),
    notificationService: notifications ?? NoopNotificationService(),
    clock: clock ?? testClockWed1000,
  );
  await controller.initialize();
  return controller;
}

/// Wraps [child] with [AppScope], [MotionScope], Material 3 theme, and optional
/// reduced motion flag so `pumpAndSettle` always completes deterministically.
Widget wrapTestApp({
  required Widget child,
  ClassPlanController? controller,
  bool disableAnimations = false,
  bool allowAmbientLoops = false,
  Brightness brightness = Brightness.light,
  int accentIndex = 0,
  Size? screenSize,
}) {
  final app = MaterialApp(
    theme: brightness == Brightness.dark
        ? AppTheme.dark(accentIndex)
        : AppTheme.light(accentIndex),
    home: child is Scaffold ? child : Scaffold(body: child),
  );

  final scoped = MotionScope(
    allowAmbientLoops: allowAmbientLoops,
    child: disableAnimations
        ? MediaQuery(
            data: MediaQueryData(
              disableAnimations: true,
              size: screenSize ?? const Size(430, 932),
            ),
            child: app,
          )
        : (screenSize != null
              ? MediaQuery(data: MediaQueryData(size: screenSize), child: app)
              : app),
  );

  if (controller != null) {
    return AppScope(controller: controller, child: scoped);
  }
  return scoped;
}
