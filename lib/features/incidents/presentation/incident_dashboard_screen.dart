import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/glass.dart';
import '../../seasons/providers/season_providers.dart';
import '../../seasons/data/models/incident.dart';
import '../../profile/providers/profile_providers.dart';
import '../../profile/data/models/user_mastery.dart';
import '../providers/timer_provider.dart';
import '../providers/role_provider.dart';
import '../providers/metrics_provider.dart';
import 'widgets/metrics_chart.dart';
import 'widgets/evidence_panel.dart';
import 'widgets/company_chat_feed.dart';
import 'widgets/status_page_card.dart';
import 'widgets/infra_config_panel.dart';
import 'widgets/notebook_panel.dart';
import '../providers/infra_config_provider.dart';
import '../providers/chaos_monkey_provider.dart';
import 'widgets/incident_header_card.dart';
import 'widgets/adaptive_hint_card.dart';

class IncidentDashboardScreen extends ConsumerWidget {
  final String incidentId;
  final String title;

  const IncidentDashboardScreen({
    super.key,
    required this.incidentId,
    required this.title,
  });

  Color _getSeverityColor(String severity) {
    switch (severity.toUpperCase()) {
      case 'CRITICAL':
        return Colors.redAccent;
      case 'HIGH':
        return Colors.orangeAccent;
      case 'MEDIUM':
        return Colors.yellowAccent;
      default:
        return AppTheme.textMuted;
    }
  }

  void _showNotebook(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.7,
            child: NotebookPanel(incidentId: incidentId),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seasonsAsyncValue = ref.watch(seasonsProvider);
    final masteryAsyncValue = ref.watch(userMasteryProvider('user_1'));
    final timerState = ref.watch(timerProvider);
    final currentRole = ref.watch(currentRoleProvider) ?? Role.backend;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: glassAppBar(
        title: title.toUpperCase(),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                timerState.formattedTime,
                style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.bug_report_outlined),
            tooltip: 'Hypothesis Flow',
            onPressed: () {
              context.push('/incident/$incidentId/hypothesis');
            },
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNotebook(context, ref),
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.edit_note, color: Colors.white),
      ),
      body: seasonsAsyncValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (seasons) {
          Incident? incident;
          for (final season in seasons) {
            try {
              incident = season.incidents.firstWhere((i) => i.id == incidentId);
              break;
            } catch (_) {
              // Not found in this season
            }
          }

          if (incident == null) {
            return const Center(child: Text('Incident not found'));
          }

          final severityColor = _getSeverityColor(incident.severity);
          final affectedServices = incident.affectedServices;

          bool showHint = false;
          if (masteryAsyncValue is AsyncData) {
            final masteries = masteryAsyncValue.value!;
            if (incident.tags.isNotEmpty) {
              double total = 0;
              for (var tag in incident.tags) {
                final m = masteries.firstWhere(
                  (m) => m.tagId == tag.id, 
                  orElse: () => UserMastery(userId: 'user_1', tagId: tag.id, totalAttempts: 0, successfulAttempts: 0)
                );
                total += m.accuracyPercentage;
              }
              final avgMastery = total / incident.tags.length;
              if (avgMastery < 50 && incident.baseDifficulty >= 1) {
                showHint = true;
              }
            }
          }

          // Build sections based on role
          final metricsAsyncValue = ref.watch(incidentMetricsProvider(incidentId));
          final chaosImpact = ref.watch(activeChaosImpactProvider);
          
          // Initialize infra config for this incident
          if (incident.configs.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ref.read(infraConfigProvider.notifier).initialize(incident!.configs);
            });
          }

          final infraConfigSection = Column(
            children: [
              InfraConfigPanel(configs: incident.configs).animate().fadeIn(delay: 150.ms),
              const SizedBox(height: 32),
            ],
          );

          final metricsSection = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('LIVE METRICS', style: AppTheme.darkTheme.textTheme.titleLarge),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    metricsAsyncValue.when(
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (err, stack) => Center(child: Text('Error loading metrics: $err')),
                      data: (metrics) {
                        if (metrics.isEmpty) {
                          return const Center(child: Text('No metric data available for this incident.'));
                        }

                        // Map phases to x-axis: Before=0, During=1, After=2
                        final phaseMap = {'Before': 0.0, 'During': 1.0, 'After': 2.0};
                        
                        final errorSpots = metrics.map((m) => FlSpot(phaseMap[m.phase] ?? 0, m.errorRate)).toList();
                        final latencySpots = metrics.map((m) => FlSpot(phaseMap[m.phase] ?? 0, m.latencyMs.toDouble())).toList();

                        // Ensure they are sorted by x-axis
                        errorSpots.sort((a, b) => a.x.compareTo(b.x));
                        latencySpots.sort((a, b) => a.x.compareTo(b.x));

                        return MetricsChart(
                          errorRates: errorSpots,
                          latencies: latencySpots,
                          onSpotTapped: (index, type) {
                            final phase = metrics.firstWhere((m) => phaseMap[m.phase] == index).phase;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('$type during $phase phase: ${type == 'Error Rate' ? '${(errorSpots[index.toInt()].y * 100).toStringAsFixed(2)}%' : '${latencySpots[index.toInt()].y.toStringAsFixed(0)}ms'}'),
                                backgroundColor: index == 1 ? AppTheme.warning : AppTheme.surfaceLight,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        );
                      },
                    ),
                    if (chaosImpact == ChaosImpact.metricDelay)
                      Container(
                        color: Colors.black54,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(color: AppTheme.warning),
                            const SizedBox(height: 12),
                            const Text(
                              'INTERMITTENT NETWORK JITTER',
                              style: TextStyle(color: AppTheme.warning, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                            ),
                            Text(
                              'Observation data packets dropped.',
                              style: TextStyle(color: AppTheme.warning.withValues(alpha: 0.7), fontSize: 8),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(),
                  ],
                ),
              ).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: 32),
            ],
          );

          final logsSection = Column(
            children: [
              Center(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.terminal, size: 18),
                  label: const Text('OPEN LOG CONSOLE'),
                  onPressed: () async {
                    await context.push('/incident/$incidentId/logs');
                  },
                ),
              ).animate().fadeIn(delay: 400.ms).scale(),
              const SizedBox(height: 32),
            ],
          );

          final evidenceSection = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('PINNED EVIDENCE', style: AppTheme.darkTheme.textTheme.titleLarge),
                  const Icon(Icons.push_pin_outlined, size: 18, color: AppTheme.textMuted),
                ],
              ),
              const SizedBox(height: 16),
              EvidencePanel(
                pinnedLogs: const [],
                onRemovePin: (logId) {},
              ).animate().fadeIn(delay: 600.ms),
            ],
          );

          List<Widget> contentChildren = [];
          if (currentRole == Role.sre) {
            contentChildren.addAll([infraConfigSection, metricsSection, logsSection, evidenceSection]);
          } else if (currentRole == Role.backend) {
            contentChildren.addAll([logsSection, infraConfigSection, metricsSection, evidenceSection]);
          } else {
            // Security: Logs first, then Evidence, then Metrics
            contentChildren.addAll([logsSection, evidenceSection, metricsSection]);
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusPageCard(severity: incident.severity).animate().fadeIn().slideY(begin: -0.1, end: 0),
                const SizedBox(height: 24),
                IncidentHeaderCard(
                  incident: incident,
                  role: currentRole,
                  affectedServices: affectedServices,
                  severityColor: severityColor,
                ).animate().fadeIn(delay: 100.ms).slideY(begin: -0.05, end: 0),
                
                if (showHint) ...[
                  const SizedBox(height: 16),
                  AdaptiveHintCard(
                    affectedService: affectedServices.isNotEmpty ? affectedServices.first : 'system',
                  ).animate().fadeIn(delay: 100.ms),
                ],
                
                const SizedBox(height: 32),
                CompanyChatFeed(incidentId: incidentId),
                const SizedBox(height: 32),
                
                ...contentChildren,
              ],
            ),
          );
        },
      ),
    );
  }
}

