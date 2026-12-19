# ClassPlan

A local-first **class timetable and reminders app** built with Flutter, Material 3, SQLite (`sqflite`), local notifications (`flutter_local_notifications`), Phosphor icons, and thoughtful motion throughout every screen.

> Starts completely empty — no demo, seed, or sample data is ever pre-populated.

## Features

- **Weekly Timetable Grid (Mon–Sun)**: Toggle between a compact 7-day matrix view and a focused daily timeline with a live current-time indicator. Tap any empty slot to create a class prefilled for that day and hour, or tap any class block to inspect, edit, duplicate, or delete it.
- **Clash & Overlap Detection**: Real-time overlap detection warns you inside the Add/Edit form before double-booking, highlights clashing blocks side-by-side in separate lanes on the grid, and summarizes conflicts on Today, Subjects, and Stats.
- **Today View with Live Countdown**: Contextual greeting, animated circular progress ring showing remaining time in an active class or countdown to the next upcoming session, and a daily timeline that refreshes cleanly every 30 seconds when ambient motion is enabled.
- **Local Class Reminders**: Weekly repeating reminders via `flutter_local_notifications` with per-class toggles and configurable lead time (5, 10, 15, 20, 30, 45, or 60 minutes).
- **Subjects Directory**: Automatically aggregates unique subjects with per-subject weekly session count, total hours, teachers, rooms, days, clash filter, search, and sorting (Name A–Z / Z–A, Most classes, Most hours).
- **Search & Filter**: Full-screen multi-token search across subject, teacher, room, notes, and weekday, paired with day filter chips, clash-only filter, and sorting.
- **Weekly Stats & Insights**: Animated KPI counters (classes/week, weekly hours, subjects, clashes/free days), interactive busiest-day bar chart, Morning/Afternoon/Evening time distribution bars, schedule window summary, and per-subject load breakdown.
- **Settings & Personalization**: Persisted Light / Dark / System theme mode with cross-fade transition, 8 curated Material 3 accent seeds, 12 class block colours, 12h/24h clock toggle, global reminder settings, onboarding replay, and confirmed data reset.
- **First-Launch Onboarding & Safeguards**: 3-page skippable onboarding walkthrough, form validation with shake feedback, confirmation dialogs on delete, and Undo snackbars after deleting a class.
- **Phosphor Icons Only**: Bundled Phosphor font families (`Regular`, `Fill`, `Bold`, `Light`) accessed via direct `const IconData` declarations for full compatibility with newer Flutter SDKs.

## Animations per Screen

All motion respects `MediaQuery.disableAnimations` and gates ambient repeating loops through `MotionScope` so widget tests complete `pumpAndSettle()` cleanly without hanging.

| Screen / Surface | Animations & Micro-Interactions |
| --- | --- |
| **Splash (`SplashScreen`)** | Spring-scale + fade emblem entrance, staggered fade + upward slide wordmark and tagline, cross-fade switcher handoff to onboarding or home shell. |
| **Onboarding (`OnboardingScreen`)** | Smooth `PageView` transitions, animated pill progress indicators (`AnimatedContainer`), per-slide fade + upward slide entrance (`flutter_animate`), tactile `PressableScale` primary button. |
| **App Shell (`HomeShell`)** | Fade-through + subtle vertical slide tab transitions (`AnimatedSwitcher`), cross-fading app bar title, animated Material 3 `NavigationBar` selection indicator, springy `PressableScale` FAB, light/dark theme cross-fade (`AppTheme.themeTransitionDuration`). |
| **Today (`TodayScreen`)** | Skeleton shimmer loading state (`SkeletonShimmer`), floating empty state badge (`EmptyStateView`), staggered card entrances (`StaggerReveal`), animated circular countdown ring (`AnimatedProgressRing`), animated clash banner reveal, press-scale cards. |
| **Timetable (`TimetableScreen`)** | Animated `Week` / `Day` mode switcher (`AnimatedSwitcher`), interactive weekday strip (`DaySelectorStrip`) with animated selection & dot indicators, fade-through sheet/detail reveals, animated empty state. |
| **Subjects (`SubjectsScreen`) & Detail (`SubjectDetailScreen`)** | Skeleton shimmer placeholder, staggered list entrances (`StaggerReveal`), tactile press-scale tiles, animated session & hour counters (`AnimatedCounter` / `AnimatedDecimalCounter`), fade-through route transitions. |
| **Stats (`StatsScreen`)** | Animated integer & decimal KPI counters, tweened Mon–Sun bar heights (`BusiestDayChart`), animated time-of-day distribution & subject-load progress bars (`AnimatedProgressBar`), staggered card reveals. |
| **Search (`SearchClassesScreen`)** | Fade-through page route transition, staggered result cards, animated empty state when no classes match filters. |
| **Add / Edit Class (`ClassFormSheet`)** | Spring-animated modal bottom sheet (`showSpringModalSheet`), horizontal error shake micro-interaction (`ShakeWidget`), animated live clash banner reveal, animated colour dot selection (`ClassColorPicker`). |
| **Class Detail (`ClassDetailSheet`)** | Spring-animated modal bottom sheet, spring-scale delete confirmation dialog (`showSpringDialog`), animated clash banner, Undo snackbar feedback. |
| **Settings (`SettingsScreen`)** | Fade-through route transition, staggered preference card reveals, animated accent swatch selection (`AccentColorPicker`), live Material 3 theme & accent cross-fade across the entire app. |

## Architecture

```text
lib/
├── main.dart                  # Wires SQLite repos, local notifications, controller
├── app.dart                   # Root MaterialApp, splash/onboarding gates, theme cross-fade
├── core/
│   ├── constants/             # App bounds, reminder options, DayOfWeek enum
│   ├── icons/                 # Bundled Phosphor icon registry
│   ├── motion/                # MotionConfig, curves, counters, bars, rings, shimmer, transitions
│   ├── theme/                 # M3 light/dark themes, 8 accent palettes, 12 class colours
│   └── utils/                 # Pure time, date/countdown, and search helpers
├── data/
│   ├── db/                    # DatabaseSchema, DatabaseHelper, SQLite & in-memory repos
│   ├── models/                # ClassSession, AppSettings, ClashReport, WeeklyStats, etc.
│   ├── notifications/         # ReminderScheduler & LocalNotificationService
│   └── services/              # ClashDetector, ClassValidator, Stats/Countdown/Subject pipelines
├── state/                     # ClassPlanController & AppScope
└── ui/
    ├── screens/               # All app screens and modal sheets
    └── widgets/               # Reusable cards, charts, pickers, banners, dialogs, snackbars
```

## Getting Started

```bash
# Install dependencies
flutter pub get

# Static analysis
flutter analyze

# Run full unit, SQLite (FFI), controller, widget & screen test suite
flutter test

# Run on a connected device or emulator
flutter run
```

### Android Release Build

```bash
export JAVA_HOME=~/workspace/android-sdk/jdk17
export JAVA_TOOL_OPTIONS=-Djava.net.preferIPv4Stack=true
export GRADLE_USER_HOME=~/workspace/overnight-8-apps/.gradle-home
flutter build apk --release
```

The compiled release APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

## Permissions

- `INTERNET` — standard Flutter tooling/network capability declared in `AndroidManifest.xml`.
- `VIBRATE` — reminder notification vibration feedback.
- `POST_NOTIFICATIONS` — Android 13+ notification display permission.
- `RECEIVE_BOOT_COMPLETED` — rescheduling local class reminders after device reboot.

## Local Storage

All data is stored locally on-device in SQLite (`classplan.db`) across two tables:
- `classes` — scheduled sessions with SQL CHECK constraints on weekday (`1..7`) and time bounds (`0 <= start_minutes < end_minutes <= 1440`).
- `app_settings` — persisted key-value preferences (theme mode, accent colour index, reminders toggle, lead time, 24-hour clock, onboarding flag).
