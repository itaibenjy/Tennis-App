import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:tennis_score_app/services/user/user_service.dart';

/// Handles FCM setup, local notification display, and push permission.
class NotificationService {
  final UserService _userService;
  final FirebaseMessaging _messaging;
  final FlutterLocalNotificationsPlugin _localNotifications;

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'tennis_live',
    'Tennis Live Scores',
    description: 'Live match score and result notifications.',
    importance: Importance.high,
  );

  NotificationService({
    required UserService userService,
    FirebaseMessaging? messaging,
    FlutterLocalNotificationsPlugin? localNotifications,
  }) : _userService = userService,
       _messaging = messaging ?? FirebaseMessaging.instance,
       _localNotifications =
           localNotifications ?? FlutterLocalNotificationsPlugin();

  // ────────────────────────────────────────────────────────────
  //  Initialise
  // ────────────────────────────────────────────────────────────

  Future<void> initialise() async {
    // Request permission (iOS / macOS)
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    // Configure local notifications
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false, // Already requested via FCM
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _localNotifications.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
      onDidReceiveNotificationResponse: _onLocalNotificationTap,
    );

    // Create Android high-priority channel
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    // Listen for foreground messages
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);

    // Listen for token refresh
    _messaging.onTokenRefresh.listen(_userService.onTokenRefresh);
  }

  // ────────────────────────────────────────────────────────────
  //  Topic subscriptions
  // ────────────────────────────────────────────────────────────

  Future<void> subscribeToPlayer(String playerId) =>
      _messaging.subscribeToTopic('player_$playerId');

  Future<void> unsubscribeFromPlayer(String playerId) =>
      _messaging.unsubscribeFromTopic('player_$playerId');

  Future<void> subscribeToTournament(String tournamentId) =>
      _messaging.subscribeToTopic('tournament_$tournamentId');

  Future<void> unsubscribeFromTournament(String tournamentId) =>
      _messaging.unsubscribeFromTopic('tournament_$tournamentId');

  // ────────────────────────────────────────────────────────────
  //  Handlers
  // ────────────────────────────────────────────────────────────

  void _onForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: message.data['matchId'],
    );
  }

  void _onLocalNotificationTap(NotificationResponse response) {
    // Navigation will be handled by GoRouter in app.dart via a notifier.
    // Here we store the payload for the router to pick up.
    _pendingPayload = response.payload;
  }

  static String? _pendingPayload;
  static String? consumePendingPayload() {
    final p = _pendingPayload;
    _pendingPayload = null;
    return p;
  }
}
