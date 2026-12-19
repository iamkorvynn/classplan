import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/db/class_repository.dart';
import 'data/db/database_helper.dart';
import 'data/db/settings_repository.dart';
import 'data/notifications/notification_service.dart';
import 'state/classplan_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dbHelper = DatabaseHelper();
  final controller = ClassPlanController(
    classRepository: SqliteClassRepository(dbHelper),
    settingsRepository: SqliteSettingsRepository(dbHelper),
    notificationService: LocalNotificationService(),
  );

  // Start async initialization while the animated splash displays.
  controller.initialize();

  runApp(ClassPlanApp(controller: controller));
}
