# Tennis Score App — Architecture Reference

A quick-reference for any AI agent or developer continuing work on this codebase.

---

## Tech Stack

| Concern | Library / Tool |
|---|---|
| Language | Dart 3 / Flutter |
| State management | `flutter_riverpod` ^2.5 |
| Navigation | `go_router` ^14 |
| Firebase | `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_messaging` |
| Auth | `google_sign_in` |
| HTTP | `dio` |
| Local storage | `hive_flutter`, `shared_preferences` |
| Local notifications | `flutter_local_notifications` |
| Environment vars | `flutter_dotenv` (`.env` bundled as asset) |
| UI extras | `cached_network_image`, `shimmer`, `lottie`, `intl` |
| Testing | `flutter_test`, `mocktail` |

---

## Folder Map

```
lib/
├── main.dart                     Entry point
├── app.dart                      MaterialApp.router, theme, notification init
├── core/
│   ├── di/providers.dart         ALL Riverpod providers (single source of truth)
│   ├── di/router.dart            GoRouter + AppShell (bottom nav)
│   ├── models/models.dart        All domain models (no generated code)
│   ├── errors/failures.dart      All typed failure classes
│   └── utils/app_theme.dart      Design tokens + ThemeData
├── services/
│   ├── tennis/tennis_api_service.dart          Abstract interface
│   ├── tennis/adapters/api_tennis_adapter.dart Concrete impl (api-tennis.com)
│   ├── auth/auth_service.dart                  Firebase Auth
│   ├── user/user_service.dart                  Firestore + NotificationPrefs
│   └── notifications/notification_service.dart FCM + local notifications
├── features/
│   ├── auth/login_screen.dart
│   ├── home/home_screen.dart
│   ├── home/widgets/match_card.dart
│   ├── home/widgets/live_badge.dart
│   ├── match_detail/match_detail_screen.dart
│   ├── settings/settings_screen.dart
│   └── search/search_screen.dart
└── platform/
    ├── widget_bridge.dart          MethodChannel → native home-screen widget
    └── live_activity_bridge.dart   MethodChannel → iOS Live Activity
```

---

## Dependency Injection Pattern

Every service is provided through `lib/core/di/providers.dart`. Features **never** instantiate services directly — they use `ref.read(serviceProvider)` or `ref.watch(dataProvider)`.

### Swapping the API provider

```dart
// lib/core/di/providers.dart  ← only file to change
final tennisApiServiceProvider = Provider<TennisApiService>((ref) {
  return ApiTennisAdapter();   // ← replace with your adapter
});
```

### Data flow

```
Screen (ConsumerWidget)
  └─ ref.watch(liveMatchesProvider)          StreamProvider
       └─ TennisApiService.getLiveMatches()  abstract
            └─ ApiTennisAdapter              concrete (Dio + api-tennis.com)
```

---

## Domain Models

All in `lib/core/models/models.dart` — plain Dart classes, no code generation.

| Class | Key Fields |
|---|---|
| `Match` | `id`, `homePlayer`, `awayPlayer`, `score: Score`, `status` (live/finished/scheduled) |
| `MatchDetail extends Match` | adds `stats: MatchStats?`, `h2h: List<H2HMatch>` |
| `Player` | `id`, `name`, `isServing`, `ranking` |
| `Score` | `sets: List<SetScore>`, `currentGame`, `opponentGame` |
| `SetScore` | `setNumber`, `homeGames`, `awayGames`, `isCompleted` |
| `Tournament` | `id`, `name`, `country`, `surface`, `category` |

---

## Theme & Design Tokens

All colours live in `AppTheme` static constants — never use raw `Color(0x…)` in widgets.

```dart
AppTheme.background   // #0A0E1A  deep navy
AppTheme.surface      // #121A2E  card
AppTheme.surfaceAlt   // #1A2340  elevated card
AppTheme.accent       // #00D46A  court green
AppTheme.live         // #FF4060  live red
AppTheme.textPrimary  // #E8EAF0
AppTheme.textSecondary // #8891A8
AppTheme.gold         // #FFD700
```

Font family: **Inter** (bundled in `assets/fonts/`, weights 400/500/600/700).

---

## Auth & Routing

- `authStateProvider` (`StreamProvider<User?>`) watches Firebase auth changes.
- `routerProvider` (`GoRouter`) redirects unauthenticated users to `/login`.
- On sign-in success `LoginScreen` calls `userService.initialiseUser()` to create/update the Firestore user doc and register the FCM token.

---

## Notification Architecture

```
FCM (background)  →  Cloud Functions fire push to device tokens in Firestore
FCM (foreground)  →  notification_service.dart shows local notification
Local tap         →  notification_service._pendingPayload consumed by router
```

Topic naming: `player_{playerId}`, `tournament_{tournamentId}`.

---

## Native Platform Bridges

### `MethodChannel('tennis/widget')`
| Method | Payload |
|---|---|
| `updateWidget` | `matchId`, `homePlayer`, `awayPlayer`, `score`, `status`, `tournamentName` |
| `clearWidget` | — |

### `MethodChannel('tennis/live_activity')`
| Method | Payload |
|---|---|
| `startActivity` | full match payload |
| `updateActivity` | full match payload |
| `endActivity` | `matchId` |

---

## Adding a New Screen

1. Create `lib/features/<feature>/<screen>_screen.dart`
2. Add a `GoRoute` entry in `lib/core/di/router.dart`
3. If the screen needs data, add a `Provider` / `FutureProvider` / `StreamProvider` in `lib/core/di/providers.dart`
4. Use `ref.watch(yourProvider)` in a `ConsumerWidget`

## Adding a New API Endpoint

1. Add the method signature to `TennisApiService` (abstract)
2. Implement it in `ApiTennisAdapter._get(...)` with a new `params` map
3. Add a private `_mapXxx` mapper that converts the raw JSON to a domain model
4. Expose a Riverpod provider in `providers.dart` wrapping the new method
