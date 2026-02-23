import 'package:tennis_score_app/core/models/models.dart';

/// Abstract contract for any tennis data source.
///
/// Concrete adapters implement this interface so the rest of the app
/// never depends on a specific API provider. Swapping providers means
/// creating a new [TennisApiService] implementation and updating the
/// Riverpod provider in `di/providers.dart`.
abstract class TennisApiService {
  /// Returns all currently live matches.
  Future<List<Match>> getLiveMatches();

  /// Returns matches scheduled for or played on [date].
  Future<List<Match>> getMatchesByDate(DateTime date);

  /// Returns full detail for a single match (stats, H2H).
  Future<MatchDetail> getMatchDetail(String matchId);

  /// Searches / lists tournaments, optionally filtered by [query].
  Future<List<Tournament>> getTournaments({String? query});

  /// Returns profile information for a player.
  Future<Player> getPlayerInfo(String playerId);
}
