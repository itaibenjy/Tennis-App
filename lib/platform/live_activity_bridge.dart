import 'package:flutter/services.dart';
import 'package:tennis_score_app/core/models/models.dart';

/// Flutter ↔ Swift bridge for iOS Live Activities (ActivityKit) and the
/// Dynamic Island.
///
/// No-ops on Android / Web — the native handler checks the platform.
///
/// Swift side: `TennisLiveActivity/LiveActivityManager.swift` handles
/// `startActivity`, `updateActivity`, and `endActivity` method calls.
class LiveActivityBridge {
  static const MethodChannel _channel = MethodChannel('tennis/live_activity');

  /// Starts a new Live Activity for the given [match].
  ///
  /// Should be called when the user taps a live match card.
  static Future<void> startActivity(Match match) async {
    try {
      await _channel.invokeMethod<void>('startActivity', _matchPayload(match));
    } on PlatformException catch (e) {
      // ignore: avoid_print
      print('[LiveActivityBridge] startActivity failed: ${e.message}');
    }
  }

  /// Updates an existing Live Activity with the latest [match] data.
  ///
  /// Call this inside the 30-second polling loop whenever the score changes.
  static Future<void> updateActivity(Match match) async {
    try {
      await _channel.invokeMethod<void>('updateActivity', _matchPayload(match));
    } on PlatformException catch (e) {
      // ignore: avoid_print
      print('[LiveActivityBridge] updateActivity failed: ${e.message}');
    }
  }

  /// Ends the Live Activity for the given [matchId].
  ///
  /// Call this when the match finishes or the user dismisses the activity.
  static Future<void> endActivity(String matchId) async {
    try {
      await _channel.invokeMethod<void>('endActivity', {'matchId': matchId});
    } on PlatformException catch (e) {
      // ignore: avoid_print
      print('[LiveActivityBridge] endActivity failed: ${e.message}');
    }
  }

  static Map<String, dynamic> _matchPayload(Match match) => {
    'matchId': match.id,
    'homePlayer': match.homePlayer.name,
    'awayPlayer': match.awayPlayer.name,
    'score': match.score.setsDisplay,
    'currentGame': match.score.currentGame,
    'opponentGame': match.score.opponentGame,
    'isLive': match.isLive,
    'tournamentName': match.tournamentName,
  };
}
