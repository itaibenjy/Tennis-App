# Tennis Score App — Implementation Plan

A cross-platform Flutter application for live tennis scores built for iOS, Android, Web, and (optionally) macOS, with companion apps for watchOS and Wear OS.

---

## Key Design Goals

| Goal | Approach |
|---|---|
| **Swappable API** | Abstract `TennisApiService` interface + concrete adapters |
| **Auth** | Firebase Auth — Google Sign-In only |
| **Per-user state** | Firestore document per user: devices, notification prefs |
| **Live scores** | Polling every 30 s via a `StreamProvider` (swap to SSE/WebSocket if API supports) |
| **Notifications** | Firebase Cloud Messaging (push) + email via Cloud Functions |
| **iOS widget / Live Activity** | WidgetKit extension + Live Activities API via method channel |
| **Android widget** | `AppWidgetProvider` via method channel |
| **Apple Watch** | watchOS WatchKit app + WatchConnectivity |
| **Wear OS** | Wear OS app via `wear` Flutter package |

---

## Setup Prerequisites

> **API Key**: You will need an API key from [api-tennis.com](https://api-tennis.com). Store it in `.env` (already bundled as a Flutter asset).

> **Firebase Project**: Create a Firebase project with iOS/Android/Web apps registered.
> - Add `android/app/google-services.json`
> - Add `ios/Runner/GoogleService-Info.plist`
> - Pass the generated `FirebaseOptions` to `Firebase.initializeApp()` in `lib/main.dart`

> **Fonts**: Download Inter from [fonts.google.com/specimen/Inter](https://fonts.google.com/specimen/Inter) and place the four weights in `assets/fonts/`.

> **Google Sign-In (iOS)**: Add your `REVERSED_CLIENT_ID` from `GoogleService-Info.plist` to `ios/Runner/Info.plist` under `CFBundleURLTypes`.

> **iOS Live Activities**: Requires a physical device (iOS 16.1+) and `NSSupportsLiveActivities` entitlement. Watch chapter 7 of this plan for the Swift side.

---

## Project Structure

```
tennis_score_app/              ← Flutter root
├── lib/
│   ├── main.dart              ← App entry point (Firebase + dotenv init)
│   ├── app.dart               ← MaterialApp.router + notification init
│   ├── core/
│   │   ├── di/
│   │   │   ├── providers.dart ← All Riverpod providers (swap adapters here)
│   │   │   └── router.dart    ← GoRouter with auth redirect + ShellRoute
│   │   ├── models/
│   │   │   └── models.dart    ← Match, Player, Score, MatchDetail, Tournament …
│   │   ├── errors/
│   │   │   └── failures.dart  ← NetworkFailure, AuthFailure, NotFoundFailure …
│   │   └── utils/
│   │       └── app_theme.dart ← Dark navy + court-green design tokens
│   ├── services/
│   │   ├── tennis/
│   │   │   ├── tennis_api_service.dart      ← ABSTRACT interface
│   │   │   └── adapters/
│   │   │       └── api_tennis_adapter.dart  ← api-tennis.com implementation
│   │   ├── auth/
│   │   │   └── auth_service.dart            ← Firebase Auth + Google Sign-In
│   │   ├── user/
│   │   │   └── user_service.dart            ← Firestore user doc + NotificationPrefs
│   │   └── notifications/
│   │       └── notification_service.dart    ← FCM + flutter_local_notifications
│   ├── features/
│   │   ├── auth/
│   │   │   └── login_screen.dart
│   │   ├── home/
│   │   │   ├── home_screen.dart
│   │   │   └── widgets/
│   │   │       ├── match_card.dart
│   │   │       └── live_badge.dart
│   │   ├── match_detail/
│   │   │   └── match_detail_screen.dart
│   │   ├── settings/
│   │   │   └── settings_screen.dart
│   │   └── search/
│   │       └── search_screen.dart
│   └── platform/
│       ├── widget_bridge.dart         ← MethodChannel('tennis/widget')
│       └── live_activity_bridge.dart  ← MethodChannel('tennis/live_activity')
├── ios/
│   ├── Runner/
│   ├── TennisWidget/          ← [TODO] WidgetKit extension
│   └── TennisLiveActivity/    ← [TODO] ActivityKit extension
├── android/
│   └── app/src/main/
│       └── TennisWidget/      ← [TODO] AppWidgetProvider
├── docs/                      ← You are here
└── .env                       ← TENNIS_API_KEY=…
```

---

## Components

### 1 — Dependency Injection (`providers.dart`)

Riverpod providers wire the entire service graph. To swap the tennis API:

```dart
// Change this one line:
final tennisApiServiceProvider = Provider<TennisApiService>((ref) {
  return ApiTennisAdapter();        // ← swap to any TennisApiService impl
});
```

### 2 — Service / Adapter Layer

**`TennisApiService`** (abstract) defines:
- `getLiveMatches()` → `List<Match>`
- `getMatchesByDate(DateTime)` → `List<Match>`
- `getMatchDetail(String matchId)` → `MatchDetail`
- `getTournaments({String? query})` → `List<Tournament>`
- `getPlayerInfo(String playerId)` → `Player`

**`ApiTennisAdapter`** implements it against `https://api.api-tennis.com/tennis/`. All JSON mapping is private inside this class.

### 3 — Authentication

`AuthService` wraps Firebase Auth + `GoogleSignIn`. Exposes `authStateChanges` stream watched by `routerProvider` for redirect logic.

### 4 — User Profile & Firestore Schema

```
users/{uid}
  displayName: string
  email: string
  photoUrl: string
  lastSeen: timestamp
  devices: [{ token, platform, updatedAt }]
  notificationPrefs: {
    pushEnabled, emailEnabled, favouritePlayerAlerts,
    matchStartAlert, setWonAlert, matchWonAlert
  }
  favourites: { playerIds: [string], tournamentIds: [string] }
```

`UserService` owns all reads/writes to this document.

### 5 — Live Scores

`liveMatchesProvider` polls `getLiveMatches()` every 30 seconds using `Stream.periodic`. The home screen observes this provider with pull-to-refresh support.

### 6 — Notifications

`NotificationService.initialise()` is called once from `app.dart`'s `initState`. It:
1. Requests FCM permission
2. Configures `flutter_local_notifications`
3. Creates Android high-priority channel
4. Listens for foreground FCM messages → shows local notification
5. Listens for token refresh → updates Firestore

### 7 — iOS Live Activities (TODO — native Swift)

`LiveActivityBridge` sends `startActivity / updateActivity / endActivity` via `MethodChannel('tennis/live_activity')`.

Native side (to be built): `ios/TennisLiveActivity/` Swift target implementing `TennisScoreAttributes` (ActivityKit) and responding to the method channel calls.

### 8 — iOS WidgetKit / Android AppWidget (TODO — native)

`WidgetBridge` sends `updateWidget / clearWidget` via `MethodChannel('tennis/widget')`.

- **iOS**: `ios/TennisWidget/` WidgetKit extension reads shared `UserDefaults` (App Group) populated by the bridge.
- **Android**: Kotlin `AppWidgetProvider` in `android/.../TennisWidget/` broadcasts triggered by the bridge.

### 9 — Apple Watch / Wear OS (V2 — not started)

Phone-side method channels will forward data over `WatchConnectivity` (iOS) / Wearable DataLayer (Android) to the companion watch apps.

---

## Routing

| Path | Screen |
|---|---|
| `/login` | `LoginScreen` (public) |
| `/home` | `HomeScreen` (live matches) |
| `/search` | `SearchScreen` |
| `/settings` | `SettingsScreen` |
| `/match/:id` | `MatchDetailScreen` |

Auth redirect: unauthenticated users are always sent to `/login`. Authenticated users accessing `/login` are forwarded to `/home`.

---

## Verification Checklist

```bash
# Dependencies
flutter pub get

# Static analysis (must pass with zero issues)
flutter analyze

# Unit tests
flutter test test/

# Run on web (no Firebase config needed for quick check)
flutter run -d chrome
```

---

## Remaining Work (Backlog)

| Item | Priority |
|---|---|
| Firebase `DefaultFirebaseOptions` setup (`flutterfire configure`) | P0 — blocks first run |
| Inter fonts in `assets/fonts/` | P0 — blocks build |
| iOS `GoogleService-Info.plist` + URL scheme | P0 — blocks iOS auth |
| `TennisWidget` Swift target (WidgetKit) | P1 |
| `TennisLiveActivity` Swift target (ActivityKit) | P1 |
| `TennisWidgetProvider.kt` (Android AppWidget) | P1 |
| Cloud Functions for FCM dispatch | P2 |
| Unit tests for adapter, auth, user service | P2 |
| Apple Watch companion app | V2 |
| Wear OS companion app | V2 |
