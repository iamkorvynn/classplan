import 'package:material_ui/material_ui.dart';

import '../core/constants/day_of_week.dart';
import '../data/db/class_repository.dart';
import '../data/db/settings_repository.dart';
import '../data/models/app_settings.dart';
import '../data/models/clash_info.dart';
import '../data/models/class_session.dart';
import '../data/models/subject_summary.dart';
import '../data/models/weekly_stats.dart';
import '../data/notifications/notification_service.dart';
import '../data/services/clash_detector.dart';
import '../data/services/stats_calculator.dart';
import '../data/services/subject_aggregator.dart';

/// Central reactive state controller for ClassPlan.
class ClassPlanController extends ChangeNotifier {
  ClassPlanController({
    required ClassRepository classRepository,
    required SettingsRepository settingsRepository,
    required NotificationService notificationService,
    DateTime Function()? clock,
  }) : _classRepo = classRepository,
       _settingsRepo = settingsRepository,
       _notifications = notificationService,
       _clock = clock ?? DateTime.now;

  final ClassRepository _classRepo;
  final SettingsRepository _settingsRepo;
  final NotificationService _notifications;
  final DateTime Function() _clock;

  List<ClassSession> _sessions = const [];
  AppSettings _settings = const AppSettings();
  ClashReport _clashReport = ClashReport.empty;
  WeeklyStats _stats = WeeklyStats.empty();
  List<SubjectSummary> _subjects = const [];
  bool _isLoading = true;
  bool _initialized = false;
  String? _errorMessage;
  int _selectedTabIndex = 0;
  DayOfWeek? _selectedTimetableDay;

  List<ClassSession> get sessions => _sessions;
  AppSettings get settings => _settings;
  ClashReport get clashReport => _clashReport;
  WeeklyStats get stats => _stats;
  List<SubjectSummary> get subjects => _subjects;
  bool get isLoading => _isLoading;
  bool get initialized => _initialized;
  String? get errorMessage => _errorMessage;
  int get selectedTabIndex => _selectedTabIndex;
  DayOfWeek get currentDay => DayOfWeek.fromDateTime(_clock());
  DayOfWeek get selectedTimetableDay => _selectedTimetableDay ?? currentDay;
  DateTime get now => _clock();

  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _notifications.initialize();
      final results = await Future.wait([
        _classRepo.getAll(),
        _settingsRepo.load(),
      ]);
      _sessions = List.unmodifiable(results[0] as List<ClassSession>);
      _settings = results[1] as AppSettings;
      _recomputeDerived();
      _initialized = true;
      await _notifications.syncAllReminders(
        sessions: _sessions,
        enabled: _settings.remindersEnabled,
        leadMinutes: _settings.reminderLeadMinutes,
      );
    } catch (e) {
      _errorMessage = 'Could not load your schedule. Please restart the app.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setTabIndex(int index) {
    if (index == _selectedTabIndex) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void setSelectedTimetableDay(DayOfWeek day) {
    if (_selectedTimetableDay == day) return;
    _selectedTimetableDay = day;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  List<ClassSession> sessionsForDay(DayOfWeek day) {
    final result = _sessions.where((s) => s.dayOfWeek == day).toList()
      ..sort((a, b) {
        final byStart = a.startMinutes.compareTo(b.startMinutes);
        return byStart != 0 ? byStart : a.endMinutes.compareTo(b.endMinutes);
      });
    return result;
  }

  Future<ClassSession> addClass(ClassSession draft) async {
    final inserted = await _classRepo.insert(draft.copyWith(clearId: true));
    _sessions = List.unmodifiable([..._sessions, inserted]);
    _sortAndRecompute();
    notifyListeners();
    await _syncNotifications();
    return inserted;
  }

  Future<void> updateClass(ClassSession updated) async {
    await _classRepo.update(updated);
    _sessions = List.unmodifiable([
      for (final item in _sessions)
        if (item.id == updated.id) updated else item,
    ]);
    _sortAndRecompute();
    notifyListeners();
    await _syncNotifications();
  }

  /// Deletes a class and returns the deleted snapshot so UI can offer Undo.
  Future<ClassSession?> deleteClass(int id) async {
    final idx = _sessions.indexWhere((s) => s.id == id);
    if (idx == -1) return null;
    final removed = _sessions[idx];
    await _classRepo.deleteById(id);
    _sessions = List.unmodifiable(_sessions.where((s) => s.id != id));
    _recomputeDerived();
    notifyListeners();
    await _syncNotifications();
    return removed;
  }

  /// Restores a previously deleted class (for Undo snackbar actions).
  Future<ClassSession> restoreClass(ClassSession deleted) async {
    final restored = await _classRepo.insert(deleted);
    _sessions = List.unmodifiable([..._sessions, restored]);
    _sortAndRecompute();
    notifyListeners();
    await _syncNotifications();
    return restored;
  }

  Future<void> clearAllClasses() async {
    await _classRepo.deleteAll();
    _sessions = const [];
    _recomputeDerived();
    notifyListeners();
    await _notifications.cancelAll();
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    await _updateSettings(_settings.copyWith(themeMode: mode));
  }

  Future<void> updateAccentIndex(int index) async {
    await _updateSettings(_settings.copyWith(accentIndex: index));
  }

  Future<void> updateUse24HourFormat(bool use24Hour) async {
    await _updateSettings(_settings.copyWith(use24HourFormat: use24Hour));
  }

  Future<bool> updateRemindersEnabled(bool enabled) async {
    var allowed = true;
    if (enabled) {
      allowed = await _notifications.requestPermissions();
    }
    await _updateSettings(_settings.copyWith(remindersEnabled: enabled));
    await _syncNotifications();
    return allowed;
  }

  Future<void> updateReminderLeadMinutes(int minutes) async {
    await _updateSettings(_settings.copyWith(reminderLeadMinutes: minutes));
    await _syncNotifications();
  }

  Future<void> completeOnboarding() async {
    await _updateSettings(_settings.copyWith(onboardingCompleted: true));
  }

  Future<void> resetOnboarding() async {
    await _updateSettings(_settings.copyWith(onboardingCompleted: false));
  }

  Future<void> _updateSettings(AppSettings next) async {
    _settings = next;
    notifyListeners();
    await _settingsRepo.save(next);
  }

  Future<void> _syncNotifications() async {
    await _notifications.syncAllReminders(
      sessions: _sessions,
      enabled: _settings.remindersEnabled,
      leadMinutes: _settings.reminderLeadMinutes,
    );
  }

  void _sortAndRecompute() {
    final sorted = [..._sessions]
      ..sort((a, b) {
        final byDay = a.dayOfWeek.isoValue.compareTo(b.dayOfWeek.isoValue);
        if (byDay != 0) return byDay;
        final byStart = a.startMinutes.compareTo(b.startMinutes);
        return byStart != 0
            ? byStart
            : a.subject.toLowerCase().compareTo(b.subject.toLowerCase());
      });
    _sessions = List.unmodifiable(sorted);
    _recomputeDerived();
  }

  void _recomputeDerived() {
    _clashReport = ClashDetector.detectAll(_sessions);
    _stats = StatsCalculator.compute(_sessions);
    _subjects = List.unmodifiable(
      SubjectAggregator.aggregate(_sessions, clashReport: _clashReport),
    );
  }
}
