import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'dart:convert';

import 'package:tennis_score_app/core/errors/failures.dart';
import 'package:tennis_score_app/core/models/models.dart';
import 'package:tennis_score_app/services/tennis/tennis_api_service.dart';

/// Concrete adapter for https://api.api-tennis.com/tennis/
///
/// Docs: https://api-tennis.com/documentation
///
/// To swap to another provider:
///  1. Create a new class implementing [TennisApiService].
///  2. Change the provider in `lib/core/di/providers.dart`.
class ApiTennisAdapter implements TennisApiService {
  static const String _baseUrl = 'https://api.api-tennis.com/tennis/';

  final Dio _dio;
  late final String _apiKey;

  ApiTennisAdapter({Dio? dio}) : _dio = dio ?? Dio() {
    _apiKey = dotenv.env['TENNIS_API_KEY'] ?? '';

    _dio.options = BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    _dio.interceptors.add(LogInterceptor(responseBody: false));
  }

  // ────────────────────────────────────────────────────────────
  //  Helpers
  // ────────────────────────────────────────────────────────────

  Map<String, dynamic> get _authParam => {'APIkey': _apiKey};

  Future<List<dynamic>> _get(Map<String, dynamic> params) async {
    try {
      final response = await _dio.get(
        '',
        queryParameters: {..._authParam, ...params},
      );

      dynamic data = response.data;

      if (data is Map && data.containsKey('result')) {
        final result = data['result'];
        if (result is List) return result;
        if (result is Map) return [result];
      }
      // Some endpoints return the list directly
      if (data is List) return data;
      return [];
    } on DioException catch (e) {
      throw NetworkFailure(
        e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      throw UnexpectedFailure(e.toString());
    }
  }

  // ────────────────────────────────────────────────────────────
  //  Interface implementation
  // ────────────────────────────────────────────────────────────

  @override
  Future<List<Match>> getLiveMatches() async {
    final raw = await _get({'method': 'get_livescore'});
    return raw.map((e) => _mapMatch(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<List<Match>> getMatchesByDate(DateTime date) async {
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final raw = await _get({
      'method': 'get_events',
      'date_start': dateStr,
      'date_stop': dateStr,
    });
    return raw.map((e) => _mapMatch(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<MatchDetail> getMatchDetail(String matchId) async {
    final raw = await _get({'method': 'get_events', 'event_id': matchId});
    if (raw.isEmpty) throw const NotFoundFailure('Match not found');
    return _mapMatchDetail(raw.first as Map<String, dynamic>);
  }

  @override
  Future<List<Tournament>> getTournaments({String? query}) async {
    final params = <String, dynamic>{'method': 'get_leagues'};
    if (query != null) params['query'] = query;
    final raw = await _get(params);
    return raw.map((e) => _mapTournament(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<Player> getPlayerInfo(String playerId) async {
    final raw = await _get({'method': 'get_players', 'player_key': playerId});
    if (raw.isEmpty) throw const NotFoundFailure('Player not found');
    return _mapPlayer(raw.first as Map<String, dynamic>, isServing: false);
  }

  // ────────────────────────────────────────────────────────────
  //  Private mappers  (API JSON → domain models)
  // ────────────────────────────────────────────────────────────

  Match _mapMatch(Map<String, dynamic> j) {
    return Match(
      id: j['event_key']?.toString() ?? '',
      tournamentId: j['league_key']?.toString() ?? '',
      tournamentName: j['league_name']?.toString() ?? '',
      round: j['event_round']?.toString() ?? '',
      status: _mapStatus(
        j['event_live']?.toString(),
        j['event_status']?.toString(),
      ),
      scheduledAt: _parseDate(j['event_date']?.toString()),
      homePlayer: _mapPlayer(
        j,
        isHome: true,
        isServing: j['event_serve']?.toString() == '1',
      ),
      awayPlayer: _mapPlayer(
        j,
        isHome: false,
        isServing: j['event_serve']?.toString() == '2',
      ),
      score: _mapScore(j),
      courtName: j['event_stadium']?.toString(),
      surface: j['event_surface']?.toString().toLowerCase(),
    );
  }

  MatchDetail _mapMatchDetail(Map<String, dynamic> j) {
    return MatchDetail(
      id: j['event_key']?.toString() ?? '',
      tournamentId: j['league_key']?.toString() ?? '',
      tournamentName: j['league_name']?.toString() ?? '',
      round: j['event_round']?.toString() ?? '',
      status: _mapStatus(
        j['event_live']?.toString(),
        j['event_status']?.toString(),
      ),
      scheduledAt: _parseDate(j['event_date']?.toString()),
      homePlayer: _mapPlayer(
        j,
        isHome: true,
        isServing: j['event_serve']?.toString() == '1',
      ),
      awayPlayer: _mapPlayer(
        j,
        isHome: false,
        isServing: j['event_serve']?.toString() == '2',
      ),
      score: _mapScore(j),
      courtName: j['event_stadium']?.toString(),
      surface: j['event_surface']?.toString().toLowerCase(),
      stats: _mapStats(j),
      h2h: _mapH2H(j['head2head'] as List<dynamic>? ?? []),
    );
  }

  Player _mapPlayer(
    Map<String, dynamic> j, {
    bool isHome = true,
    required bool isServing,
  }) {
    final prefix = isHome ? 'home' : 'away';
    return Player(
      id: j['${prefix}_team_key']?.toString() ?? '',
      name: j['event_${prefix}_team']?.toString() ?? '',
      nationality: j['${prefix}_player_country']?.toString(),
      flagUrl: j['${prefix}_player_flag']?.toString(),
      photoUrl: j['${prefix}_player_photo']?.toString(),
      ranking: int.tryParse(j['${prefix}_player_ranking']?.toString() ?? ''),
      isServing: isServing,
    );
  }

  Score _mapScore(Map<String, dynamic> j) {
    final sets = <SetScore>[];
    for (var i = 1; i <= 5; i++) {
      final home = int.tryParse(j['event_home_set_$i']?.toString() ?? '');
      final away = int.tryParse(j['event_away_set_$i']?.toString() ?? '');
      if (home != null && away != null) {
        sets.add(
          SetScore(
            setNumber: i,
            homeGames: home,
            awayGames: away,
            isCompleted:
                i <
                (int.tryParse(j['event_current_set']?.toString() ?? '0') ?? 0),
          ),
        );
      }
    }
    return Score(
      sets: sets,
      currentGame: j['event_home_final_result']?.toString() ?? '',
      opponentGame: j['event_away_final_result']?.toString() ?? '',
    );
  }

  MatchStats? _mapStats(Map<String, dynamic> j) {
    final stats = j['statistics'] as Map<String, dynamic>?;
    if (stats == null) return null;
    StatPair stat(String key) => StatPair(
      label: key,
      homeValue: num.tryParse(stats['home_$key']?.toString() ?? '') ?? 0,
      awayValue: num.tryParse(stats['away_$key']?.toString() ?? '') ?? 0,
    );
    return MatchStats(
      aces: stat('aces'),
      doubleFaults: stat('double_faults'),
      firstServePercentage: stat('first_serve_percentage'),
      firstServePointsWon: stat('first_serve_points_won'),
      secondServePointsWon: stat('second_serve_points_won'),
      breakPointsConverted: stat('break_points_converted'),
      totalPointsWon: stat('total_points_won'),
    );
  }

  List<H2HMatch> _mapH2H(List<dynamic> list) {
    return list.map((e) {
      final j = e as Map<String, dynamic>;
      return H2HMatch(
        date: j['event_date']?.toString() ?? '',
        tournament: j['league_name']?.toString() ?? '',
        surface: j['event_surface']?.toString() ?? '',
        result: j['score']?.toString() ?? '',
        winnerId: j['winner_id']?.toString() ?? '',
      );
    }).toList();
  }

  Tournament _mapTournament(Map<String, dynamic> j) {
    return Tournament(
      id: j['league_key']?.toString() ?? '',
      name: j['league_name']?.toString() ?? '',
      country: j['country_name']?.toString(),
      surface: j['league_surface']?.toString(),
      category: j['league_type']?.toString(),
    );
  }

  String _mapStatus(String? liveFlag, String? statusStr) {
    if (liveFlag == '1') return 'live';
    final s = statusStr?.toLowerCase() ?? '';
    if (s.contains('finish') || s.contains('ft')) return 'finished';
    if (s.contains('cancel') || s.contains('postpone')) return 'postponed';
    return 'scheduled';
  }

  DateTime? _parseDate(String? s) {
    if (s == null || s.isEmpty) return null;
    return DateTime.tryParse(s);
  }
}
