import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/glass.dart';
import '../data/models/leaderboard_entry.dart';
import '../providers/leaderboard_providers.dart';

/// Global Readiness Leaderboard. Ranks the player against a roster of mock
/// competitors by composite operational readiness score.
class LeaderboardScreen extends ConsumerWidget {
  final String userId;
  const LeaderboardScreen({super.key, this.userId = 'user_1'});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boardAsync = ref.watch(leaderboardProvider(userId));

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: glassAppBar(title: 'GLOBAL LEADERBOARD'),
      body: boardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Text('Could not load leaderboard: $err',
              style: const TextStyle(color: AppTheme.error)),
        ),
        data: (entries) {
          final me = entries.firstWhere(
            (e) => e.isCurrentUser,
            orElse: () => entries.last,
          );
          return Column(
            children: [
              _RankSummary(me: me, total: entries.length)
                  .animate()
                  .fadeIn()
                  .slideY(begin: -0.1),
              const Divider(height: 1, color: AppTheme.border),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: entries.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: AppTheme.border, indent: 16, endIndent: 16),
                  itemBuilder: (context, i) {
                    return _LeaderboardRow(entry: entries[i])
                        .animate()
                        .fadeIn(delay: (20 * i).ms);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RankSummary extends StatelessWidget {
  final LeaderboardEntry me;
  final int total;
  const _RankSummary({required this.me, required this.total});

  @override
  Widget build(BuildContext context) {
    final percentile = (100 * (1 - (me.rank - 1) / total)).round();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: GlassCard(
      accent: AppTheme.primary,
      highlight: true,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('YOUR STANDING',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, letterSpacing: 1.2)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('#${me.rank}',
                  style: const TextStyle(
                      color: AppTheme.primary, fontSize: 40, fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              Text('of $total',
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(me.readinessScore.toStringAsFixed(1),
                      style: const TextStyle(
                          color: AppTheme.success, fontSize: 28, fontWeight: FontWeight.bold)),
                  const Text('READINESS',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 11, letterSpacing: 1)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('Top $percentile% of investigators',
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
        ],
      ),
      ),
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  final LeaderboardEntry entry;
  const _LeaderboardRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    final highlight = entry.isCurrentUser;
    return Container(
      color: highlight ? AppTheme.primary.withValues(alpha: 0.10) : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          SizedBox(width: 40, child: _RankBadge(rank: entry.rank)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.isCurrentUser ? '${entry.name} (You)' : entry.name,
                  style: TextStyle(
                    color: highlight ? AppTheme.primary : AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text('${entry.title} · Lvl ${entry.level}',
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(entry.readinessScore.toStringAsFixed(1),
                  style: const TextStyle(
                      color: AppTheme.success, fontWeight: FontWeight.bold, fontSize: 16)),
              Text('${entry.xp} XP',
                  style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

class _RankBadge extends StatelessWidget {
  final int rank;
  const _RankBadge({required this.rank});

  @override
  Widget build(BuildContext context) {
    if (rank <= 3) {
      final colors = {
        1: const Color(0xFFFFD700), // gold
        2: const Color(0xFFC0C0C0), // silver
        3: const Color(0xFFCD7F32), // bronze
      };
      final color = colors[rank]!;
      return Container(
        alignment: Alignment.center,
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 1.5),
        ),
        child: Text('$rank',
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
      );
    }
    return Text('$rank',
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w600, fontSize: 15));
  }
}
