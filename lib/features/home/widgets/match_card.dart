import 'package:flutter/material.dart';
import 'package:tennis_score_app/core/models/models.dart';
import 'package:tennis_score_app/core/utils/app_theme.dart';

/// Card displaying a single tennis match with score, players,
/// tournament info, and live/status badge.
class MatchCard extends StatelessWidget {
  final Match match;
  final VoidCallback onTap;

  const MatchCard({super.key, required this.match, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: match.isLive
                ? AppTheme.live.withValues(alpha: 0.3)
                : AppTheme.divider,
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tournament + status row
              Row(
                children: [
                  _SurfaceDot(surface: match.surface),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${match.tournamentName}  ·  ${match.round}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _StatusBadge(status: match.status),
                ],
              ),
              const SizedBox(height: 12),
              // Players & score
              _PlayerRow(
                player: match.homePlayer,
                sets: match.score.sets,
                isHome: true,
                currentGame: match.isLive ? match.score.currentGame : null,
              ),
              const SizedBox(height: 8),
              _PlayerRow(
                player: match.awayPlayer,
                sets: match.score.sets,
                isHome: false,
                currentGame: match.isLive ? match.score.opponentGame : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayerRow extends StatelessWidget {
  final Player player;
  final List<SetScore> sets;
  final bool isHome;
  final String? currentGame;

  const _PlayerRow({
    required this.player,
    required this.sets,
    required this.isHome,
    this.currentGame,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Serving indicator
        SizedBox(
          width: 10,
          child: player.isServing
              ? Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppTheme.accent,
                    shape: BoxShape.circle,
                  ),
                )
              : null,
        ),
        const SizedBox(width: 4),
        // Player name
        Expanded(
          child: Text(
            player.name,
            style: TextStyle(
              fontSize: 15,
              fontWeight: player.isServing ? FontWeight.w700 : FontWeight.w500,
              color: player.isServing
                  ? AppTheme.textPrimary
                  : AppTheme.textSecondary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        // Set scores
        ...sets.map(
          (s) => _SetBox(
            games: isHome ? s.homeGames : s.awayGames,
            isCurrentSet: !s.isCompleted,
          ),
        ),
        // Current game point
        if (currentGame != null) ...[
          const SizedBox(width: 6),
          SizedBox(
            width: 32,
            child: Text(
              currentGame!,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.accent,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ],
    );
  }
}

class _SetBox extends StatelessWidget {
  final int games;
  final bool isCurrentSet;

  const _SetBox({required this.games, required this.isCurrentSet});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      margin: const EdgeInsets.only(left: 4),
      decoration: BoxDecoration(
        color: isCurrentSet
            ? AppTheme.accent.withValues(alpha: 0.12)
            : AppTheme.surfaceAlt,
        borderRadius: BorderRadius.circular(6),
      ),
      alignment: Alignment.center,
      child: Text(
        '$games',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: isCurrentSet ? AppTheme.accent : AppTheme.textPrimary,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (status) {
      case 'live':
        color = AppTheme.live;
        label = 'LIVE';
      case 'finished':
        color = AppTheme.textSecondary;
        label = 'FT';
      case 'postponed':
        color = AppTheme.gold;
        label = 'PST';
      default:
        color = AppTheme.accent;
        label = 'SCH';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _SurfaceDot extends StatelessWidget {
  final String? surface;
  const _SurfaceDot({this.surface});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (surface?.toLowerCase()) {
      case 'clay':
        color = const Color(0xFFCC6633);
      case 'grass':
        color = const Color(0xFF4CAF50);
      case 'carpet':
        color = const Color(0xFF9C27B0);
      default:
        color = const Color(0xFF607D8B); // hard / unknown
    }
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
