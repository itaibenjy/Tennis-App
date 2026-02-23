import 'package:flutter/services.dart';
import 'package:tennis_score_app/core/models/models.dart';

/// Communicates with the native Android/iOS home-screen widget providers
/// via a MethodChannel.
///
/// On iOS this triggers a WidgetKit timeline reload.
/// On Android this triggers a `BroadcastReceiver` that calls
/// `AppWidgetManager.updateAppWidget()`.
class WidgetBridge {
  static const MethodChannel _channel = MethodChannel('tennis/widget');

  /// Sends the provided [match] data to the native widget layer so
  /// the home-screen widget can reflect the current score.
  static Future<void> updateWidget(Match match) async {
    try {
      await _channel.invokeMethod<void>('updateWidget', {
        'matchId': match.id,
        'homePlayer': match.homePlayer.name,
        'awayPlayer': match.awayPlayer.name,
        'score': match.score.setsDisplay,
        'status': match.status,
        'tournamentName': match.tournamentName,
      });
    } on PlatformException catch (e) {
      // Widget updates are non-critical; swallow the error and log it.
      // ignore: avoid_print
      print('[WidgetBridge] updateWidget failed: ${e.message}');
    }
  }

  /// Clears the widget data (e.g. when user signs out or match ends).
  static Future<void> clearWidget() async {
    try {
      await _channel.invokeMethod<void>('clearWidget');
    } on PlatformException catch (e) {
      // ignore: avoid_print
      print('[WidgetBridge] clearWidget failed: ${e.message}');
    }
  }
}
