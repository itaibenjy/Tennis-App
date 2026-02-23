# Tennis Score App — AI Development Guide

This document is written specifically for AI coding assistants (like Gemini/Antigravity) continuing work on this project. Read this before any architectural decisions.

---

## Quick Context

This is a **cross-platform Flutter app** (iOS, Android, Web) that shows live ATP/WTA tennis scores, sends push notifications, and drives iOS home-screen widgets / Live Activities and Android home-screen widgets.

The codebase is **complete at the Dart layer** (all files analyzed and verified). What remains is native Swift/Kotlin targets and Firebase configuration.

---

## Reading Order for a New Agent

Before making changes, read these files in order:

1. `docs/architecture.md` — understand the folder structure and DI pattern
2. `lib/core/di/providers.dart` — understand how services connect to UI
3. `lib/core/models/models.dart` — understand the domain model
4. The specific feature file you're working on

---

## Critical Rules

### 1. Never add a dependency without checking `pubspec.yaml` first
Run `grep <package_name> pubspec.yaml` before importing. If it's missing, add it and run `flutter pub get`.

### 2. Don't instantiate services directly in widgets
Always use `ref.read(serviceProvider)` or `ref.watch(dataProvider)`. If a service doesn't have a provider yet, add one to `lib/core/di/providers.dart`.

### 3. Don't change existing models in a breaking way
All features depend on `lib/core/models/models.dart`. Adding fields is fine (make them optional); removing or renaming fields breaks the adapter AND all UI widgets.

### 4. The adapter is the only place that knows about the API JSON shape
All raw JSON → domain model mapping must stay inside `api_tennis_adapter.dart`. Do not spread JSON parsing across feature files.

### 5. Always run `flutter analyze` before finishing
```bash
flutter analyze --no-pub   # fast, does not re-resolve dependencies
```
There must be **zero errors** and **zero warnings** before any session is complete.

---

## Common Tasks

### Add a new screen

```bash
# 1. Create the file
touch lib/features/<feature>/<name>_screen.dart

# 2. Add a GoRoute in lib/core/di/router.dart
GoRoute(path: '/your-path', builder: (ctx, state) => YourScreen())

# 3. Optionally add a Riverpod provider in lib/core/di/providers.dart

# 4. Run analyzer
flutter analyze --no-pub
```

### Add a new API endpoint

1. Add the abstract method to `lib/services/tennis/tennis_api_service.dart`  
2. Implement `_get(...)` + a private `_mapXxx` mapper in `api_tennis_adapter.dart`  
3. Add a provider in `providers.dart`  
4. Run `flutter analyze --no-pub`

### Add a notification preference

1. Add the `bool` field to `NotificationPrefs` in `lib/services/user/user_service.dart`  
2. Update `fromMap`, `toMap`, and `copyWith`  
3. Add a toggle in `lib/features/settings/settings_screen.dart`

### Update the live polling interval

In `lib/core/di/providers.dart`:
```dart
final liveMatchesProvider = StreamProvider<List<Match>>((ref) {
  final service = ref.read(tennisApiServiceProvider);
  return Stream.periodic(
    const Duration(seconds: 30),   // ← change this
    (_) => service.getLiveMatches(),
  ).asyncMap((f) => f).distinct();
});
```

---

## Native Targets Still Needed

### iOS — `TennisWidget` (WidgetKit)
- New Xcode target: `Widget Extension`
- Reads shared `UserDefaults` (App Group ID: `group.com.yourcompany.tennisapp`)
- Flutter side updates via `WidgetBridge.updateWidget(match)` → writes to shared UserDefaults → calls `WidgetCenter.shared.reloadAllTimelines()`

### iOS — `TennisLiveActivity` (ActivityKit)
- New Xcode target: `Widget Extension` with `NSSupportsLiveActivities = YES`
- Define `TennisScoreAttributes: ActivityAttributes`
- Flutter side calls `LiveActivityBridge.startActivity(match)` via method channel
- Swift handler: `Activity<TennisScoreAttributes>.request(...)` / `.update(...)` / `.end(...)`

### Android — `TennisWidgetProvider` (AppWidgetProvider)
- Create `android/.../widget/TennisWidgetProvider.kt`
- Register in `AndroidManifest.xml`
- Flutter `WidgetBridge` sends a `BroadcastIntent` that triggers `AppWidgetManager.updateAppWidget()`
- Layout: `res/layout/tennis_widget.xml` using `RemoteViews`

### Firebase Cloud Functions
- `functions/index.js` (Node.js)
- Trigger on Firestore match document update → read `users` with `favourites.playerIds` containing affected player → FCM multicast

---

## Environment Variables

`.env` (bundled as Flutter asset, never committed with real secrets):

```
TENNIS_API_KEY=your_key_here
```

Reading in code:
```dart
dotenv.env['TENNIS_API_KEY']  // returns String? — handle null gracefully
```

---

## Known Design Decisions & Rationale

| Decision | Reason |
|---|---|
| `withValues(alpha:)` instead of `withOpacity()` | `withOpacity` is deprecated in Flutter 3.31+; analyzer flags it |
| `StreamProvider` for live scores (not WebSocket) | api-tennis.com is REST-only; upgrade later if SSE becomes available |
| `SetOptions(merge: true)` everywhere in Firestore | Prevents overwriting fields from other clients (e.g., other devices) |
| `NotificationPrefs` embedded in `UserService` | Keeps the Firestore document atomic; avoids subcollection overhead |
| Separate `MatchDetail extends Match` | Avoids loading stats/H2H into the list view; only fetched on demand |
| Platform bridges return void and swallow `PlatformException` | Widget/Live Activity updates are non-critical; app should not crash if the native side isn't wired up yet |
