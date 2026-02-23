// Core domain models for the Tennis Score App

/// Represents a live or completed tennis match
class Match {
  final String id;
  final String tournamentId;
  final String tournamentName;
  final String round;
  final String status; // "live", "finished", "scheduled", "postponed"
  final DateTime? scheduledAt;
  final Player homePlayer;
  final Player awayPlayer;
  final Score score;
  final String? courtName;
  final String? surface; // "hard", "clay", "grass", "carpet"

  const Match({
    required this.id,
    required this.tournamentId,
    required this.tournamentName,
    required this.round,
    required this.status,
    this.scheduledAt,
    required this.homePlayer,
    required this.awayPlayer,
    required this.score,
    this.courtName,
    this.surface,
  });

  bool get isLive => status == 'live';
  bool get isFinished => status == 'finished';
  bool get isScheduled => status == 'scheduled';
}

/// Represents a tennis player
class Player {
  final String id;
  final String name;
  final String? nationality;
  final String? flagUrl;
  final String? photoUrl;
  final int? ranking;
  final bool isServing;

  const Player({
    required this.id,
    required this.name,
    this.nationality,
    this.flagUrl,
    this.photoUrl,
    this.ranking,
    this.isServing = false,
  });
}

/// Represents the current score of a match
class Score {
  final List<SetScore> sets;
  final String currentGame; // "0", "15", "30", "40", "AD"
  final String opponentGame;
  final int? tiebreakHome;
  final int? tiebreakAway;

  const Score({
    required this.sets,
    required this.currentGame,
    required this.opponentGame,
    this.tiebreakHome,
    this.tiebreakAway,
  });

  /// Returns the completed sets score as a readable string e.g. "6-4, 3-2"
  String get setsDisplay =>
      sets.map((s) => '${s.homeGames}-${s.awayGames}').join(', ');
}

/// Score for a single set
class SetScore {
  final int setNumber;
  final int homeGames;
  final int awayGames;
  final int? homeTiebreak;
  final int? awayTiebreak;
  final bool isCompleted;

  const SetScore({
    required this.setNumber,
    required this.homeGames,
    required this.awayGames,
    this.homeTiebreak,
    this.awayTiebreak,
    this.isCompleted = false,
  });
}

/// Extended match information including head-to-head, statistics
class MatchDetail extends Match {
  final MatchStats? stats;
  final List<H2HMatch> h2h;

  const MatchDetail({
    required super.id,
    required super.tournamentId,
    required super.tournamentName,
    required super.round,
    required super.status,
    super.scheduledAt,
    required super.homePlayer,
    required super.awayPlayer,
    required super.score,
    super.courtName,
    super.surface,
    this.stats,
    this.h2h = const [],
  });
}

/// Match statistics (aces, double faults, first serve %, etc.)
class MatchStats {
  final StatPair aces;
  final StatPair doubleFaults;
  final StatPair firstServePercentage;
  final StatPair firstServePointsWon;
  final StatPair secondServePointsWon;
  final StatPair breakPointsConverted;
  final StatPair totalPointsWon;

  const MatchStats({
    required this.aces,
    required this.doubleFaults,
    required this.firstServePercentage,
    required this.firstServePointsWon,
    required this.secondServePointsWon,
    required this.breakPointsConverted,
    required this.totalPointsWon,
  });
}

/// A stat value pair (home vs away)
class StatPair {
  final String label;
  final num homeValue;
  final num awayValue;
  final bool isPercentage;

  const StatPair({
    required this.label,
    required this.homeValue,
    required this.awayValue,
    this.isPercentage = false,
  });
}

/// A historical head-to-head match entry
class H2HMatch {
  final String date;
  final String tournament;
  final String surface;
  final String result; // e.g. "6-4, 3-6, 6-3"
  final String winnerId;

  const H2HMatch({
    required this.date,
    required this.tournament,
    required this.surface,
    required this.result,
    required this.winnerId,
  });
}

/// Represents a tennis tournament
class Tournament {
  final String id;
  final String name;
  final String? country;
  final String? city;
  final String? surface;
  final String? category; // "Grand Slam", "ATP 1000", etc.
  final DateTime? startDate;
  final DateTime? endDate;

  const Tournament({
    required this.id,
    required this.name,
    this.country,
    this.city,
    this.surface,
    this.category,
    this.startDate,
    this.endDate,
  });
}
