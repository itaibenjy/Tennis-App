# Tennis Score App

A cross-platform Flutter application providing live tennis scores, matches, player states, and history using the [API-Tennis](https://api-tennis.com/) service. Features include Firebase Authentication (Google Sign-In), cross-platform support (Web, iOS, Android), and local caching.

## Features

- **Live Scores & Matches**: Real-time tennis match updates, live scores, and daily schedules.
- **Authentication**: Secure Google Sign-In powered by Firebase Authentication.
- **Cross-Platform**: Runs on iOS, Android, and Web browsers.
- **State Management**: Built with Riverpod for robust and scalable state management.
- **Data Caching**: Utilizes Hive and SharedPreferences for offline data caching and faster load times.
- **Push Notifications**: Firebase Cloud Messaging (FCM) integration for live match updates.

## Prerequisites

Before running the project, make sure you have the following installed:
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (^3.11.0)
- [Dart SDK](https://dart.dev/get-dart)
- A Firebase project set up for iOS, Android, and Web.
- API Key from [API-Tennis.com](https://api-tennis.com/)

## Getting Started

### 1. Clone the repository
```bash
git clone <your-repo-url>
cd tennis_score_app
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Environment Setup
Create a `.env` file in the root of your project and add your API-Tennis key:
```env
TENNIS_API_KEY=your_api_key_here
```
*(Note: The `.env` file is intentionally ignored in `.gitignore` to keep your API key secure).*

### 4. Firebase Setup
Ensure you have initialized Firebase for your specific platforms using the FlutterFire CLI:
```bash
flutterfire configure
```
Make sure to enable Google Sign-In in your Firebase Console authentication providers.

### 5. Run the App
To run the app on your connected device or emulator:
```bash
flutter run
```
To run specifically on web:
```bash
flutter run -d chrome
```

## Project Structure (lib/)
- `/core`: Application-wide configurations, routing, themes, and error handling.
- `/features`: UI screens and feature-specific widgets (e.g., authentication, live scores).
- `/services`: Abstractions for external APIs (Firebase, API-Tennis) and local storage (Hive).
- `/shared`: Reusable generic widgets and styling across the app.

## Additional Resources
- A Postman collection for the Tennis API is generated locally (`api_tennis_postman_collection.json`) to help test endpoints directly. Do not commit this file.

## Built With
- [Flutter](https://flutter.dev/)
- [Riverpod](https://riverpod.dev/)
- [Firebase](https://firebase.google.com/)
- [Dio](https://pub.dev/packages/dio)
- [Hive](https://pub.dev/packages/hive)
