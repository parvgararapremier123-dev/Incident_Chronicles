import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../shared/theme/app_theme.dart';
import '../providers/profile_providers.dart';
import 'widgets/xp_bar.dart';
import 'widgets/badge_item.dart';
import 'widgets/readiness_radar_chart.dart';
import '../data/models/user_profile.dart';
import '../data/models/badge.dart' as model;

class ProfileScreen extends ConsumerWidget {
  final String userId;

  const ProfileScreen({super.key, this.userId = 'user_1'});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider(userId));
    final badgesAsync = ref.watch(userBadgesProvider(userId));
    final statsAsync = ref.watch(userStatsProvider(userId));
    final masteryAsync = ref.watch(userMasteryProvider(userId));

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('INVESTIGATOR PROFILE'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(userProfileProvider(userId));
          ref.invalidate(userBadgesProvider(userId));
          ref.invalidate(userStatsProvider(userId));
          ref.invalidate(userMasteryProvider(userId));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(profileAsync),
              const SizedBox(height: 32),
              _buildStatsGrid(statsAsync),
              const SizedBox(height: 32),
              _buildReadinessScore(statsAsync),
              const SizedBox(height: 32),
              _buildBadgeCollection(badgesAsync),
              const SizedBox(height: 32),
              _buildMasteryStats(masteryAsync),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AsyncValue<UserProfile?> profileAsync) {
    return profileAsync.when(
      data: (user) {
        if (user == null) return const Center(child: Text('User not found'));
        return Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.primary, width: 2),
                  ),
                  child: const CircleAvatar(
                    radius: 40,
                    backgroundColor: AppTheme.surfaceElevated,
                    child: Icon(Icons.person, size: 40, color: AppTheme.primary),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name.toUpperCase(),
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.warning.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.warning.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.local_fire_department, color: AppTheme.warning, size: 16)
                              .animate(onPlay: (controller) => controller.repeat())
                              .shake(duration: 2.seconds, hz: 2),
                            const SizedBox(width: 6),
                            Text(
                              '${user.streak} DAY STREAK',
                              style: const TextStyle(
                                color: AppTheme.warning,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.verified_user, color: AppTheme.primary, size: 16)
                              .animate(onPlay: (controller) => controller.repeat())
                              .shimmer(duration: 3.seconds),
                            const SizedBox(width: 6),
                            Text(
                              '${user.dailyChallengeStreak} ON-CALL HERO STREAK',
                              style: const TextStyle(
                                color: AppTheme.primary,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ).animate().fadeIn().slideX(begin: -0.1, end: 0),
            const SizedBox(height: 24),
            XPBar(currentXP: user.xp, level: user.level)
              .animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  Widget _buildStatsGrid(AsyncValue<Map<String, dynamic>> statsAsync) {
    return statsAsync.when(
      data: (stats) {
        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.4,
          children: [
            _buildStatCard('INCIDENTS SOLVED', '${stats['incidentsSolved'] ?? 0}', Icons.check_circle_outline),
            _buildStatCard('AVG. ACCURACY', '${(stats['avgAccuracy'] ?? 0).toStringAsFixed(1)}%', Icons.gps_fixed),
            _buildStatCard('DAILY STREAK', '${stats['streak'] ?? 0}', Icons.bolt),
            _buildStatCard('LOGS VIEWED', '${stats['logsViewed'] ?? 0}', Icons.remove_red_eye_outlined),
          ],
        ).animate().fadeIn(delay: 400.ms);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppTheme.textMuted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppTheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadinessScore(AsyncValue<Map<String, dynamic>> statsAsync) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'OPERATIONAL READINESS',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 16),
        statsAsync.when(
          data: (stats) {
            // Calculate an aggregate readiness score
            double readiness = (
              (stats['avgAccuracy'] ?? 0) * 0.3 + 
              (stats['optimalRate'] ?? 0) * 0.4 + 
              (stats['expertTags'] ?? 0) * 10.0 + 
              (stats['avgPinned'] ?? 0) * 5.0
            ).clamp(0, 100).toDouble();

            return Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                children: [
                  ReadinessRadarChart(stats: stats),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('AGGREGATE SCORE', style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.bold)),
                      Text(
                        '${readiness.toStringAsFixed(1)} / 100',
                        style: const TextStyle(color: AppTheme.primary, fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error: $err')),
        ),
      ],
    ).animate().fadeIn(delay: 500.ms);
  }

  Widget _buildBadgeCollection(AsyncValue<List<model.Badge>> badgesAsync) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'BADGE COLLECTION',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 16),
        badgesAsync.when(
          data: (badges) {
            if (badges.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: const Center(child: Text('No badges available.')),
              );
            }
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.8,
              ),
              itemCount: badges.length,
              itemBuilder: (context, index) {
                final badge = badges[index];
                return BadgeItem(badge: badge, isUnlocked: badge.isUnlocked);
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error: $err')),
        ),
      ],
    ).animate().fadeIn(delay: 600.ms);
  }

  Widget _buildMasteryStats(AsyncValue<List<dynamic>> masteryAsync) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'TAG MASTERY',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 16),
        masteryAsync.when(
          data: (masteryList) {
            if (masteryList.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: const Center(child: Text('Solve incidents to build your mastery.', style: TextStyle(color: AppTheme.textMuted))),
              );
            }
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                children: masteryList.map((m) {
                  final accuracy = m.accuracyPercentage;
                  Color barColor = AppTheme.error;
                  if (accuracy >= 80) {
                    barColor = AppTheme.success;
                  } else if (accuracy >= 50) barColor = AppTheme.warning;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              m.tagName ?? m.tagId,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${accuracy.toStringAsFixed(0)}% (${m.successfulAttempts}/${m.totalAttempts})',
                              style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: m.totalAttempts == 0 ? 0 : (m.successfulAttempts / m.totalAttempts),
                            backgroundColor: AppTheme.surfaceLight,
                            valueColor: AlwaysStoppedAnimation<Color>(barColor),
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error: $err')),
        ),
      ],
    ).animate().fadeIn(delay: 800.ms);
  }
}
