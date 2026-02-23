# Tennis Score App — Development Walkthrough

Documents what has been built, verified, and what remains for future sprints.

---

## Session 1 — Planning (approved)

Designed the full app architecture:
- Swappable `TennisApiService` adapter pattern
- Firebase Auth + Firestore user model
- Live score polling via Riverpod `StreamProvider`
- FCM + local notifications
- iOS Live Activities + WidgetKit bridges
- Android AppWidget bridge
- Apple Watch / Wear OS companion apps (V2 scope)

---

## Session 2 — Core Implementation

### Written

All Dart source files are now complete and pass `flutter analyze` with **zero issues**.

#### Core
- `lib/core/models/models.dart` — all domain models
- `lib/core/errors/failures.dart` — typed failure hierarchy
- `lib/core/utils/app_theme.dart` — dark navy + court-green design system
- `lib/core/di/providers.dart` — full Riverpod provider graph
- `lib/core/di/router.dart` — GoRouter + `AppShell` bottom navigation

#### Services
- `lib/services/tennis/tennis_api_service.dart` — abstract interface
- `lib/services/tennis/adapters/api_tennis_adapter.dart` — `Dio`-based impl for api-tennis.com with full JSON → model mapping
- `lib/services/auth/auth_service.dart` — Firebase Auth + Google Sign-In
- `lib/services/user/user_service.dart` — Firestore user doc, devices, notification prefs, favourites
- `lib/services/notifications/notification_service.dart` — FCM setup, local notification display, topic subscriptions

#### Features
- `lib/features/auth/login_screen.dart` — animated logo, Google Sign-In button, error state
- `lib/features/home/home_screen.dart` — live match list, pull-to-refresh, skeleton loader
- `lib/features/home/widgets/match_card.dart` — set boxes, serving indicator, surface dot, status badge
- `lib/features/home/widgets/live_badge.dart` — pulsing LIVE animation
- `lib/features/match_detail/match_detail_screen.dart` — score header, player avatars, stats bar chart, H2H history
- `lib/features/settings/settings_screen.dart` — profile card, Firestore-backed notification toggles, sign-out
- `lib/features/search/search_screen.dart` — live-filtered tournament list

#### Platform Bridges
- `lib/platform/widget_bridge.dart` — `MethodChannel('tennis/widget')`
- `lib/platform/live_activity_bridge.dart` — `MethodChannel('tennis/live_activity')`

### Verification

```
$ flutter pub get   →  ✅ 133 packages resolved
$ flutter analyze   →  ✅ No issues found!
```

---

## Before First Run

| Step | Details |
|---|---|
| 1. Firebase config | Run `flutterfire configure` or manually add `google-services.json` and `GoogleService-Info.plist` |
| 2. API key | Set `TENNIS_API_KEY=<your_key>` in `.env` |
| 3. Inter fonts | Place `Inter-{Regular,Medium,SemiBold,Bold}.ttf` in `assets/fonts/` |
| 4. Google Sign-In iOS | Add `REVERSED_CLIENT_ID` URL scheme to `ios/Runner/Info.plist` |

---

## Remaining Backlog

| Item | Priority | Notes |
|---|---|---|
| `flutterfire configure` + `firebase_options.dart` | P0 | Blocks first run |
| Inter font files | P0 | Blocks build |
| iOS `GoogleService-Info.plist` + URL scheme | P0 | Blocks iOS auth |
| Unit tests for adapter / auth / user service | P1 | `test/` dir ready |
| `TennisWidget` Swift target (WidgetKit) | P1 | Native iOS |
| `TennisLiveActivity` Swift target (ActivityKit) | P1 | Native iOS |
| `TennisWidgetProvider.kt` (Android AppWidget) | P1 | Native Android |
| Cloud Functions for FCM notification dispatch | P2 | Node.js / Firebase Functions |
| Apple Watch companion app | V2 | WatchConnectivity |
| Wear OS companion app | V2 | Wearable DataLayer |
