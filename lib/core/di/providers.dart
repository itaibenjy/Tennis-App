import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tennis_score_app/core/models/models.dart';
import 'package:tennis_score_app/services/auth/auth_service.dart';
import 'package:tennis_score_app/services/notifications/notification_service.dart';
import 'package:tennis_score_app/services/tennis/adapters/api_tennis_adapter.dart';
import 'package:tennis_score_app/services/tennis/tennis_api_service.dart';
import 'package:tennis_score_app/services/user/user_service.dart';

// ─────────────────────────────────────────────────────────────
//  Service providers
// ─────────────────────────────────────────────────────────────

/// Change this single line to swap the API provider.
final tennisApiServiceProvider = Provider<TennisApiService>((ref) {
  return ApiTennisAdapter();
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final userServiceProvider = Provider<UserService>((ref) {
  return UserService();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(userService: ref.read(userServiceProvider));
});

// ─────────────────────────────────────────────────────────────
//  Auth state
// ─────────────────────────────────────────────────────────────

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.read(authServiceProvider).authStateChanges;
});

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authStateProvider).value;
});

// ─────────────────────────────────────────────────────────────
//  Live scores
// ─────────────────────────────────────────────────────────────

/// Polls live matches every 30 seconds.
final liveMatchesProvider = StreamProvider<List<Match>>((ref) {
  final service = ref.read(tennisApiServiceProvider);
  return Stream.periodic(
    const Duration(seconds: 30),
    (_) => service.getLiveMatches(),
  ).asyncMap((future) => future).distinct();
});

/// Watches matches for a specific date.
final matchesByDateProvider = FutureProvider.family<List<Match>, DateTime>((
  ref,
  date,
) {
  return ref.read(tennisApiServiceProvider).getMatchesByDate(date);
});

/// Fetches full detail for a match.
final matchDetailProvider = FutureProvider.family<MatchDetail, String>((
  ref,
  matchId,
) {
  return ref.read(tennisApiServiceProvider).getMatchDetail(matchId);
});

/// Fetches tournaments, optionally filtered.
final tournamentsProvider = FutureProvider.family<List<Tournament>, String?>((
  ref,
  query,
) {
  return ref.read(tennisApiServiceProvider).getTournaments(query: query);
});
