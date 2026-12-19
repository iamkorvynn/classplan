import 'package:material_ui/material_ui.dart';

import 'classplan_controller.dart';

/// InheritedNotifier scope giving descendants reactive access to [ClassPlanController].
class AppScope extends InheritedNotifier<ClassPlanController> {
  const AppScope({
    super.key,
    required ClassPlanController controller,
    required super.child,
  }) : super(notifier: controller);

  static ClassPlanController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found in widget tree.');
    return scope!.notifier!;
  }

  static ClassPlanController read(BuildContext context) {
    final element = context
        .getElementForInheritedWidgetOfExactType<AppScope>();
    final scope = element?.widget as AppScope?;
    assert(scope != null, 'No AppScope found in widget tree.');
    return scope!.notifier!;
  }
}
