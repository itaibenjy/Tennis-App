import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:tennis_score_app/core/di/providers.dart';
import 'package:tennis_score_app/core/utils/app_theme.dart';
import 'package:tennis_score_app/features/home/widgets/match_card.dart';
import 'package:tennis_score_app/features/home/widgets/live_badge.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liveMatches = ref.watch(liveMatchesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Text('Tennis '),
            Text('Live', style: TextStyle(color: AppTheme.accent)),
          ],
        ),
        actions: [
          // Live indicator dot
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: liveMatches.when(
              data: (matches) =>
                  matches.isEmpty ? const SizedBox.shrink() : const LiveBadge(),
              loading: () => const SizedBox.shrink(),
              error: (err, st) => const SizedBox.shrink(),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.accent,
        backgroundColor: AppTheme.surface,
        onRefresh: () => ref.refresh(liveMatchesProvider.future),
        child: CustomScrollView(
          slivers: [
            // Section header
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Text(
                  'Live Matches',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
            ),

            liveMatches.when(
              loading: () => SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => const _MatchCardSkeleton(),
                  childCount: 5,
                ),
              ),
              error: (error, _) => SliverFillRemaining(
                child: _ErrorState(message: error.toString()),
              ),
              data: (matches) {
                if (matches.isEmpty) {
                  return const SliverFillRemaining(child: _EmptyState());
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: MatchCard(
                        match: matches[index],
                        onTap: () => context.go('/match/${matches[index].id}'),
                      ),
                    ),
                    childCount: matches.length,
                  ),
                );
              },
            ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  const _ErrorState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            color: AppTheme.textSecondary,
            size: 48,
          ),
          const SizedBox(height: 16),
          const Text(
            'Could not load matches',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.accent.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.sports_tennis,
              color: AppTheme.accent,
              size: 40,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No live matches right now',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Check back later or browse upcoming matches.',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Shimmer-style skeleton card while loading
class _MatchCardSkeleton extends StatelessWidget {
  const _MatchCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
