import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/theme/app_theme.dart';
import '../domain/outcome_engine.dart';
import '../../profile/providers/profile_providers.dart';
import '../../incidents/providers/role_provider.dart';
import '../../incidents/providers/note_providers.dart';
import '../../incidents/domain/post_mortem_generator.dart';
import '../../logs/providers/log_providers.dart';
import '../../seasons/providers/season_providers.dart';
import '../../seasons/providers/daily_challenge_provider.dart';

class OutcomeScreen extends ConsumerStatefulWidget {
  final OutcomeResult result;

  const OutcomeScreen({super.key, required this.result});

  @override
  ConsumerState<OutcomeScreen> createState() => _OutcomeScreenState();
}

class _OutcomeScreenState extends ConsumerState<OutcomeScreen> {
  bool _isSaving = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _saveAttempt();
    });
  }

  Future<void> _saveAttempt() async {
    try {
      final repo = ref.read(userRepositoryProvider);
      final dailyChallenge = await ref.read(dailyChallengeProvider.future);
      final isDaily = dailyChallenge.incident?.id == widget.result.incidentId;

      await repo.saveAttemptAndUpdateMastery(
        userId: 'user_1', // Hardcoded for MVP
        incidentId: widget.result.incidentId,
        isSuccess: widget.result.status == 'Success' || widget.result.status == 'Partial',
        isOptimal: widget.result.isOptimal,
        isDaily: isDaily,
        timeSpentSeconds: widget.result.timeSpentSeconds,
        xpEarned: widget.result.xpEarned,
      );
      ref.invalidate(userStatsProvider);
      ref.invalidate(userProfileProvider);
      ref.invalidate(userMasteryProvider);
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _generatePostMortem() async {
    final seasons = await ref.read(seasonsProvider.future);
    final role = ref.read(currentRoleProvider) ?? Role.backend;
    final note = await ref.read(noteProvider(widget.result.incidentId).future);
    final pinnedLogs = await ref.read(logRepositoryProvider).getPinnedLogs(widget.result.incidentId);
    
    String title = 'Unknown Incident';
    String severity = 'LOW';
    
    for (var season in seasons) {
      for (var inc in season.incidents) {
        if (inc.id == widget.result.incidentId) {
          title = inc.title;
          severity = inc.severity;
          break;
        }
      }
    }

    final report = PostMortemReport(
      incidentTitle: title,
      severity: severity,
      role: role,
      resolutionTimeSeconds: widget.result.timeSpentSeconds,
      detectionTimeSeconds: widget.result.detectionTimeSeconds,
      evidenceScore: widget.result.evidenceScore,
      infraOptimalityScore: widget.result.infraOptimalityScore,
      analysisNotes: note?.content ?? '',
      evidenceLogs: pinnedLogs,
      fixConsequence: widget.result.feedback,
      isOptimal: widget.result.isOptimal,
      generatedAt: DateTime.now(),
    );

    if (mounted) {
      context.push('/post-mortem', extra: report);
    }
  }

  Widget _buildAdvancedMetrics(OutcomeResult result) {
    return Column(
      children: [
        const Text(
          'ANALYTICAL DEBRIEF',
          style: TextStyle(
            color: AppTheme.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildMetricCard(
              'TTD', 
              '${result.detectionTimeSeconds ?? 0}s', 
              'Time to Detect', 
              Icons.visibility_outlined
            ),
            const SizedBox(width: 12),
            _buildMetricCard(
              'EVIDENCE', 
              '${result.evidenceScore.toInt()}%', 
              'Critical Logs Pinned', 
              Icons.push_pin_outlined
            ),
            const SizedBox(width: 12),
            _buildMetricCard(
              'TUNING', 
              '${result.infraOptimalityScore.toInt()}%', 
              'Infra Optimality', 
              Icons.tune_outlined
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard(String label, String value, String description, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceElevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: AppTheme.primary),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSuccess = widget.result.status == 'Success';

    return Scaffold(
      appBar: AppBar(
        title: const Text('INCIDENT OUTCOME'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: _isSaving 
            ? const CircularProgressIndicator()
            : SingleChildScrollView(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isSuccess ? Icons.check_circle_outline : Icons.error_outline,
                      size: 100,
                      color: isSuccess ? AppTheme.success : AppTheme.error,
                    ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),
                    const SizedBox(height: 24),
                    Text(
                      isSuccess ? 'INCIDENT RESOLVED' : 'RESOLUTION FAILED',
                      style: AppTheme.darkTheme.textTheme.headlineMedium?.copyWith(
                        color: isSuccess ? AppTheme.success : AppTheme.error,
                      ),
                    ).animate().fadeIn(delay: 200.ms),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'CORRECTNESS: ${widget.result.score}%',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primary),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'TIME TAKEN: ${widget.result.timeSpentSeconds}s',
                            style: const TextStyle(fontSize: 14, color: AppTheme.textMuted),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            widget.result.feedback,
                            textAlign: TextAlign.center,
                            style: AppTheme.darkTheme.textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 24),
                          const Divider(color: AppTheme.border),
                          const SizedBox(height: 16),
                          _buildAdvancedMetrics(widget.result),
                        ],
                      ),
                    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(height: 32),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.bolt, color: AppTheme.primary),
                          const SizedBox(width: 8),
                          Text(
                            '+${widget.result.xpEarned} XP EARNED',
                            style: const TextStyle(fontSize: 20, color: AppTheme.primary, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 600.ms).scale(curve: Curves.elasticOut),
                    const SizedBox(height: 64),
                    Column(
                      children: [
                        if (isSuccess)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.description_outlined),
                              onPressed: _generatePostMortem,
                              label: const Text('GENERATE POST-MORTEM'),
                            ),
                          ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (!isSuccess)
                              Padding(
                                padding: const EdgeInsets.only(right: 16.0),
                                child: OutlinedButton(
                                  onPressed: () {
                                    context.pop();
                                  },
                                  child: const Text('RETRY'),
                                ),
                              ),
                            ElevatedButton(
                              onPressed: () {
                                context.go('/');
                              },
                              child: Text(isSuccess ? 'NEXT INCIDENT' : 'RETURN TO BASE'),
                            ),
                          ],
                        ),
                      ],
                    ).animate().fadeIn(delay: 800.ms),
                  ],
                ),
              ),
      ),
    );
  }
}

