import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tennis_score_app/core/di/providers.dart';
import 'package:tennis_score_app/core/models/models.dart';
import 'package:tennis_score_app/core/utils/app_theme.dart';

class MatchDetailScreen extends ConsumerWidget {
  final String matchId;
  const MatchDetailScreen({super.key, required this.matchId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchAsync = ref.watch(matchDetailProvider(matchId));

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Match Detail'),
      ),
      body: matchAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.accent),
        ),
        error: (e, _) => _ErrorBody(message: e.toString()),
        data: (match) => _MatchBody(match: match),
      ),
    );
  }
}

class _MatchBody extends StatelessWidget {
  final MatchDetail match;
  const _MatchBody({required this.match});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // Score header card
        SliverToBoxAdapter(child: _ScoreHeader(match: match)),
        // Stats section
        if (match.stats != null) ...[
          _sectionHeader('Match Statistics'),
          SliverToBoxAdapter(child: _StatsPanel(stats: match.stats!)),
        ],
        // H2H section
        if (match.h2h.isNotEmpty) ...[
          _sectionHeader('Head to Head'),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) =>
                  _H2HRow(h2h: match.h2h[i], homePlayerId: match.homePlayer.id),
              childCount: match.h2h.length,
            ),
          ),
        ],
        const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
      ],
    );
  }
}

Widget _sectionHeader(String title) => SliverToBoxAdapter(
  child: Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
    child: Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppTheme.textPrimary,
        letterSpacing: -0.3,
      ),
    ),
  ),
);

class _ScoreHeader extends StatelessWidget {
  final MatchDetail match;
  const _ScoreHeader({required this.match});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: match.isLive
              ? AppTheme.live.withValues(alpha: 0.3)
              : AppTheme.divider,
        ),
      ),
      child: Column(
        children: [
          // Tournament row
          Text(
            '${match.tournamentName}  ·  ${match.round}',
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          // Score grid
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Home player column
                Expanded(
                  child: Column(
                    children: [
                      _PlayerAvatar(player: match.homePlayer),
                      const SizedBox(height: 8),
                      Text(
                        match.homePlayer.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppTheme.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (match.homePlayer.ranking != null)
                        Text(
                          'ATP #${match.homePlayer.ranking}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                // Score column
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ...match.score.sets.map(
                            (s) => Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 3,
                              ),
                              child: Column(
                                children: [
                                  _ScoreNum(
                                    value: s.homeGames,
                                    isBig: !s.isCompleted,
                                  ),
                                  const SizedBox(height: 4),
                                  _ScoreNum(
                                    value: s.awayGames,
                                    isBig: !s.isCompleted,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (match.isLive) ...[
                            const SizedBox(width: 8),
                            Column(
                              children: [
                                _GamePoint(
                                  point: match.score.currentGame,
                                  isServing: match.homePlayer.isServing,
                                ),
                                const SizedBox(height: 4),
                                _GamePoint(
                                  point: match.score.opponentGame,
                                  isServing: match.awayPlayer.isServing,
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                // Away player column
                Expanded(
                  child: Column(
                    children: [
                      _PlayerAvatar(player: match.awayPlayer),
                      const SizedBox(height: 8),
                      Text(
                        match.awayPlayer.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppTheme.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (match.awayPlayer.ranking != null)
                        Text(
                          'ATP #${match.awayPlayer.ranking}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (match.isLive) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.live.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.live.withValues(alpha: 0.3)),
              ),
              child: const Text(
                '● LIVE',
                style: TextStyle(
                  color: AppTheme.live,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PlayerAvatar extends StatelessWidget {
  final Player player;
  const _PlayerAvatar({required this.player});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.surfaceAlt,
        border: Border.all(
          color: player.isServing ? AppTheme.accent : AppTheme.divider,
          width: player.isServing ? 2 : 1,
        ),
      ),
      child: player.photoUrl != null
          ? ClipOval(
              child: Image.network(
                player.photoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (c, err, s) => _initials(player.name),
              ),
            )
          : _initials(player.name),
    );
  }

  Widget _initials(String name) {
    final parts = name.trim().split(' ');
    final initials = parts.length >= 2
        ? '${parts.first[0]}${parts.last[0]}'
        : name.substring(0, 1).toUpperCase();
    return Center(
      child: Text(
        initials,
        style: const TextStyle(
          color: AppTheme.textSecondary,
          fontWeight: FontWeight.w700,
          fontSize: 18,
        ),
      ),
    );
  }
}

class _ScoreNum extends StatelessWidget {
  final int value;
  final bool isBig;
  const _ScoreNum({required this.value, required this.isBig});

  @override
  Widget build(BuildContext context) {
    return Text(
      '$value',
      style: TextStyle(
        fontSize: isBig ? 28 : 20,
        fontWeight: FontWeight.w800,
        color: isBig ? AppTheme.textPrimary : AppTheme.textSecondary,
      ),
    );
  }
}

class _GamePoint extends StatelessWidget {
  final String point;
  final bool isServing;
  const _GamePoint({required this.point, required this.isServing});

  @override
  Widget build(BuildContext context) {
    return Text(
      point,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: isServing ? AppTheme.accent : AppTheme.textSecondary,
      ),
    );
  }
}

class _StatsPanel extends StatelessWidget {
  final MatchStats stats;
  const _StatsPanel({required this.stats});

  @override
  Widget build(BuildContext context) {
    final rows = [
      stats.aces,
      stats.doubleFaults,
      stats.firstServePercentage,
      stats.firstServePointsWon,
      stats.secondServePointsWon,
      stats.breakPointsConverted,
      stats.totalPointsWon,
    ];

    final labels = [
      'Aces',
      'Double Faults',
      '1st Serve %',
      '1st Serve Won',
      '2nd Serve Won',
      'Break Pts Won',
      'Total Pts Won',
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: rows.length,
        separatorBuilder: (_, i) => const Divider(height: 1),
        itemBuilder: (context, i) => _StatRow(label: labels[i], stat: rows[i]),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final StatPair stat;
  const _StatRow({required this.label, required this.stat});

  @override
  Widget build(BuildContext context) {
    final total = (stat.homeValue + stat.awayValue).toDouble();
    final homeRatio = total == 0 ? 0.5 : stat.homeValue / total;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          // Label row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${stat.homeValue}',
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${stat.awayValue}',
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 4,
              child: Row(
                children: [
                  Expanded(
                    flex: (homeRatio * 100).round(),
                    child: Container(color: AppTheme.accent),
                  ),
                  Expanded(
                    flex: ((1 - homeRatio) * 100).round(),
                    child: Container(
                      color: AppTheme.accent.withValues(alpha: 0.25),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _H2HRow extends StatelessWidget {
  final H2HMatch h2h;
  final String homePlayerId;
  const _H2HRow({required this.h2h, required this.homePlayerId});

  @override
  Widget build(BuildContext context) {
    final homeWon = h2h.winnerId == homePlayerId;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 40,
              decoration: BoxDecoration(
                color: homeWon ? AppTheme.accent : AppTheme.live,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    h2h.tournament,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${h2h.date}  ·  ${h2h.surface}',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              h2h.result,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  final String message;
  const _ErrorBody({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppTheme.live, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Could not load match',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
