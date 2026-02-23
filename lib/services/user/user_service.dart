import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// Manages the Firestore user document: profile, registered devices,
/// notification preferences, and favourite players/tournaments.
class UserService {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  final FirebaseMessaging _messaging;

  UserService({
    FirebaseFirestore? db,
    FirebaseAuth? auth,
    FirebaseMessaging? messaging,
  })  : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _messaging = messaging ?? FirebaseMessaging.instance;

  // ────────────────────────────────────────────────────────────
  //  Document reference helpers
  // ────────────────────────────────────────────────────────────

  String get _uid => _auth.currentUser!.uid;

  DocumentReference<Map<String, dynamic>> get _userDoc =>
      _db.collection('users').doc(_uid);

  // ────────────────────────────────────────────────────────────
  //  Initialise / update user doc on login
  // ────────────────────────────────────────────────────────────

  /// Creates or partially-updates the user document after sign-in.
  /// Also registers the current device FCM token.
  Future<void> initialiseUser(User firebaseUser) async {
    final token = await _messaging.getToken();

    await _userDoc.set(
      {
        'displayName': firebaseUser.displayName,
        'email': firebaseUser.email,
        'photoUrl': firebaseUser.photoURL,
        'lastSeen': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    if (token != null) {
      await _registerDevice(token);
    }
  }

  // ────────────────────────────────────────────────────────────
  //  Device registration
  // ────────────────────────────────────────────────────────────

  Future<void> _registerDevice(String token) async {
    final platform = _platformString();
    await _userDoc.update({
      'devices': FieldValue.arrayUnion([
        {
          'token': token,
          'platform': platform,
          'updatedAt': FieldValue.serverTimestamp(),
        }
      ]),
    });
  }

  /// Call this when the FCM token refreshes.
  Future<void> onTokenRefresh(String newToken) => _registerDevice(newToken);

  /// Removes a device token (e.g., on sign-out).
  Future<void> removeDevice(String token) async {
    // Firestore arrayRemove matches exact elements — we removed by token field.
    final snap = await _userDoc.get();
    final devices = List<Map>.from(snap.data()?['devices'] ?? []);
    final toRemove = devices.where((d) => d['token'] == token).toList();
    if (toRemove.isNotEmpty) {
      await _userDoc.update({
        'devices': FieldValue.arrayRemove(toRemove),
      });
    }
  }

  // ────────────────────────────────────────────────────────────
  //  Notification preferences
  // ────────────────────────────────────────────────────────────

  Future<NotificationPrefs> getNotificationPrefs() async {
    final snap = await _userDoc.get();
    final data = snap.data()?['notificationPrefs'] as Map<String, dynamic>?;
    return NotificationPrefs.fromMap(data ?? {});
  }

  Future<void> updateNotificationPrefs(NotificationPrefs prefs) async {
    await _userDoc.set(
      {'notificationPrefs': prefs.toMap()},
      SetOptions(merge: true),
    );
  }

  // ────────────────────────────────────────────────────────────
  //  Favourites
  // ────────────────────────────────────────────────────────────

  Future<void> addFavouritePlayer(String playerId) async {
    await _userDoc.update({
      'favourites.playerIds': FieldValue.arrayUnion([playerId]),
    });
  }

  Future<void> removeFavouritePlayer(String playerId) async {
    await _userDoc.update({
      'favourites.playerIds': FieldValue.arrayRemove([playerId]),
    });
  }

  Future<void> addFavouriteTournament(String tournamentId) async {
    await _userDoc.update({
      'favourites.tournamentIds': FieldValue.arrayUnion([tournamentId]),
    });
  }

  Future<void> removeFavouriteTournament(String tournamentId) async {
    await _userDoc.update({
      'favourites.tournamentIds': FieldValue.arrayRemove([tournamentId]),
    });
  }

  Stream<List<String>> favouritePlayerIdsStream() {
    return _userDoc.snapshots().map((snap) {
      final favs = snap.data()?['favourites'] as Map<String, dynamic>?;
      return List<String>.from(favs?['playerIds'] ?? []);
    });
  }

  // ────────────────────────────────────────────────────────────
  //  Helpers
  // ────────────────────────────────────────────────────────────

  String _platformString() {
    // Use Platform.isIOS / isAndroid at call site if needed;
    // messenger token already encodes platform.
    return 'unknown';
  }
}

/// Notification preferences model.
class NotificationPrefs {
  final bool pushEnabled;
  final bool emailEnabled;
  final bool favouritePlayerAlerts;
  final bool matchStartAlert;
  final bool setWonAlert;
  final bool matchWonAlert;

  const NotificationPrefs({
    this.pushEnabled = true,
    this.emailEnabled = false,
    this.favouritePlayerAlerts = true,
    this.matchStartAlert = true,
    this.setWonAlert = false,
    this.matchWonAlert = true,
  });

  factory NotificationPrefs.fromMap(Map<String, dynamic> m) {
    return NotificationPrefs(
      pushEnabled: m['pushEnabled'] as bool? ?? true,
      emailEnabled: m['emailEnabled'] as bool? ?? false,
      favouritePlayerAlerts: m['favouritePlayerAlerts'] as bool? ?? true,
      matchStartAlert: m['matchStartAlert'] as bool? ?? true,
      setWonAlert: m['setWonAlert'] as bool? ?? false,
      matchWonAlert: m['matchWonAlert'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'pushEnabled': pushEnabled,
        'emailEnabled': emailEnabled,
        'favouritePlayerAlerts': favouritePlayerAlerts,
        'matchStartAlert': matchStartAlert,
        'setWonAlert': setWonAlert,
        'matchWonAlert': matchWonAlert,
      };

  NotificationPrefs copyWith({
    bool? pushEnabled,
    bool? emailEnabled,
    bool? favouritePlayerAlerts,
    bool? matchStartAlert,
    bool? setWonAlert,
    bool? matchWonAlert,
  }) {
    return NotificationPrefs(
      pushEnabled: pushEnabled ?? this.pushEnabled,
      emailEnabled: emailEnabled ?? this.emailEnabled,
      favouritePlayerAlerts:
          favouritePlayerAlerts ?? this.favouritePlayerAlerts,
      matchStartAlert: matchStartAlert ?? this.matchStartAlert,
      setWonAlert: setWonAlert ?? this.setWonAlert,
      matchWonAlert: matchWonAlert ?? this.matchWonAlert,
    );
  }
}
