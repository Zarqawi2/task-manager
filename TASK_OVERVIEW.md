## Task Manager – Architecture & Feature Overview

### Stack
- Flutter, GetX (routing, state, localization), intl (dates), local notifications.
- Local persistence (JSON via `TaskStorage`), responsive sizing helper (`Responsive`).

### Routing (GetX)
- Defined in `lib/routes/app_routes.dart`, wired in `main.dart` (`GetMaterialApp`).
- Navigation: `Get.toNamed(Routes.addTask, arguments: taskId?)`, `Get.toNamed(Routes.details, arguments: taskId)`, `Get.back()`.

### State Management (GetX)
- `TaskController` (`lib/controllers/task_controller.dart`)
  - Data: `RxList<Task> tasks`; filters (search, category, priority, completion), sort option, `_now` ticking clock.
  - Timer: 1s `Timer.periodic` updates `_now` and `tasks.refresh()` → live countdown/overdue UI.
  - Methods: add/update/delete, toggle completion, schedule quick reminders, `filteredTasks` getter applies filters/sort, `remainingLabel` builds “Due in/Overdue” text.
- `ThemeController`: toggles light/dark.
- `LanguageController`: toggles EN ↔ Kurdish Sorani and RTL.
- UI binds with `Obx` so changes propagate instantly without manual refresh.

### Data & Persistence
- Model: `lib/models/task.dart` (id, title, description, category, priority, dueDate, isCompleted).
- Storage: `lib/services/task_storage.dart` reads/writes tasks locally (JSON). Loaded on startup; `ever(tasks, ...)` saves on any mutation → offline-friendly.

### Notifications
- `lib/services/notification_service.dart`: schedules local notifications for due dates and quick reminders (10m, 1h, 24h).
- Handles Android exact-alarm restriction by catching `exact_alarms_not_permitted`. Notifications are (re)scheduled on add/update; canceled on complete/delete.

### Localization & RTL
- Strings in `lib/localization/app_translations.dart` (EN, Kurdish Sorani).
- Language toggle via `LanguageController`; `GetMaterialApp` applies locale and text direction. Kurdish uses RTL automatically.

### Responsiveness
- `lib/utils/responsive.dart` scales padding, text, and icon sizes; used across screens/widgets to prevent overflow on different devices.

### Screens & Flow
- Splash → Home/List → Add/Edit → Task Details.
- Home (`lib/screens/home_screen.dart`):
  - Summary cards (Active/Completed/Overdue) with live counts.
  - Search; filters: status (All/Active/Done/Overdue), priority chips, category chips; sort (due date/priority).
  - Task list of `TaskCard`s (`lib/widgets/task_card.dart`): title, priority pill, ticking countdown pill, due-date tag, category tag, delete button, completion checkbox; overdue turns red.
  - FAB to add task; empty state CTA; theme and language toggles in the app bar.
- Add/Edit (`lib/screens/add_task_screen.dart`):
  - Form: title, description, category (defaults to “General” if empty), priority, date picker, time picker.
  - Save → controller add/update → persist + (re)schedule notifications.
- Task Details (`lib/screens/task_detail_screen.dart`):
  - Priority color, due date/time, live “time remaining/overdue.”
  - Quick reminders (10m, 1h, 24h), mark complete switch, edit, delete; status and category shown.

### Key Behaviors
- Real-time updates: countdown/overdue and summary counts tick via 1s timer and Rx observables.
- Filters/search/sort recalculate `filteredTasks` reactively—no manual refresh.
- Theme/locale toggles apply globally; RTL for Kurdish.
- Local notifications for deadlines and quick reminders with graceful permission handling.

### Files to know
- Routing: `lib/routes/app_routes.dart`, `main.dart`
- Controllers: `lib/controllers/task_controller.dart`, `theme_controller.dart`, `language_controller.dart`
- Screens: `lib/screens/home_screen.dart`, `add_task_screen.dart`, `task_detail_screen.dart`, `splash_screen.dart`
- Widgets: `lib/widgets/task_card.dart`
- Services: `lib/services/task_storage.dart`, `lib/services/notification_service.dart`
- Localization: `lib/localization/app_translations.dart`
- Responsive helper: `lib/utils/responsive.dart`

### Quick demo script (5 minutes)
1) Home: show summary cards ticking; search/filter/sort; toggle theme and language (RTL).
2) Add a task: set title/description/category/priority/date/time → save → see it appear with live countdown.
3) Show overdue behavior (set a near-future time); watch countdown pill tick.
4) Open details: show time remaining, quick reminders, mark complete.
5) Delete a task; watch counts update instantly.
