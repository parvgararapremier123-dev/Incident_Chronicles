import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../domain/outcome_engine.dart';
import '../providers/hypothesis_providers.dart';
import '../../seasons/providers/season_providers.dart';
import '../../incidents/providers/timer_provider.dart';
import '../data/models/hypothesis.dart';
import '../data/models/fix.dart';
import '../../seasons/data/models/incident.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/glass.dart';

import '../../incidents/providers/infra_config_provider.dart';
import '../../logs/providers/log_providers.dart';

class HypothesisFlowScreen extends ConsumerStatefulWidget {
  final String incidentId;

  const HypothesisFlowScreen({super.key, required this.incidentId});

  @override
  ConsumerState<HypothesisFlowScreen> createState() => _HypothesisFlowScreenState();
}

class _HypothesisFlowScreenState extends ConsumerState<HypothesisFlowScreen> {
  int _currentStep = 0;
  Hypothesis? _selectedHypothesis;
  Fix? _selectedFix;

  /// A large, clearly-tappable choice card with an obvious selected state.
  Widget _optionCard({
    required String title,
    String? subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        onTap: onTap,
        accent: selected ? AppTheme.primary : null,
        highlight: selected,
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              selected ? Icons.check_circle : Icons.radio_button_unchecked,
              color: selected ? AppTheme.primary : AppTheme.textMuted,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: selected ? AppTheme.textPrimary : AppTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(subtitle, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12, height: 1.4)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hypothesesAsync = ref.watch(hypothesesProvider(widget.incidentId));
    final seasonsAsync = ref.watch(seasonsProvider);

    return hypothesesAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, stack) => Scaffold(body: Center(child: Text('Error: $err'))),
      data: (hypotheses) {
        return seasonsAsync.when(
          loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (err, stack) => Scaffold(body: Center(child: Text('Error: $err'))),
          data: (seasons) {
            Incident? incident;
            for (var season in seasons) {
              for (var inc in season.incidents) {
                if (inc.id == widget.incidentId) {
                  incident = inc;
                  break;
                }
              }
              if (incident != null) break;
            }

            if (incident == null) {
              return const Scaffold(body: Center(child: Text('Incident not found')));
            }

            final bool canContinue = _currentStep == 0
                ? _selectedHypothesis != null
                : _currentStep == 1
                    ? _selectedFix != null
                    : (_selectedHypothesis != null && _selectedFix != null);

            return Scaffold(
              backgroundColor: Colors.transparent,
              appBar: glassAppBar(title: 'SOLVE: ${incident.title.toUpperCase()}'),
              body: Stepper(
                currentStep: _currentStep,
                controlsBuilder: (context, details) {
                  final isLast = _currentStep == 2;
                  return Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Row(
                      children: [
                        ElevatedButton(
                          onPressed: canContinue ? details.onStepContinue : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isLast ? AppTheme.success : AppTheme.primary,
                          ),
                          child: Text(isLast ? 'DEPLOY FIX' : 'CONTINUE'),
                        ),
                        const SizedBox(width: 12),
                        if (_currentStep > 0)
                          TextButton(
                            onPressed: details.onStepCancel,
                            child: const Text('BACK'),
                          ),
                      ],
                    ),
                  );
                },
                onStepContinue: () async {
                  if (_currentStep < 2) {
                    setState(() => _currentStep += 1);
                  } else {
                    final engine = OutcomeEngine();
                    final timerState = ref.read(timerProvider);
                    ref.read(timerProvider.notifier).stop();

                    final pinnedLogs = await ref.read(logRepositoryProvider).getPinnedLogs(incident!.id);
                    final userConfigs = ref.read(infraConfigProvider).values;

                    final result = engine.calculateOutcome(
                      incident: incident,
                      timeSpentSeconds: timerState.elapsedSeconds,
                      detectionTimeSeconds: timerState.detectionTimeSeconds,
                      pinnedLogIds: pinnedLogs.map((l) => l.id).toList(),
                      userConfigs: userConfigs,
                      selectedHypothesisId: _selectedHypothesis?.id ?? '',
                      selectedFix: _selectedFix,
                      logsExaminedCount: 45, // Placeholder
                    );
                    if (context.mounted) {
                      context.push('/outcome', extra: result);
                    }
                  }
                },
                onStepCancel: () {
                  if (_currentStep > 0) {
                    setState(() => _currentStep -= 1);
                  }
                },
                steps: [
                  Step(
                    title: const Text('Root Cause'),
                    subtitle: const Text('What is actually causing this incident?'),
                    content: Column(
                      children: hypotheses
                          .map((h) => _optionCard(
                                title: h.title,
                                subtitle: h.description,
                                selected: _selectedHypothesis == h,
                                onTap: () => setState(() {
                                  _selectedHypothesis = h;
                                  _selectedFix = null;
                                }),
                              ))
                          .toList(),
                    ),
                    isActive: _currentStep >= 0,
                  ),
                  Step(
                    title: const Text('Mitigation / Fix'),
                    subtitle: const Text('How will you resolve it?'),
                    content: _selectedHypothesis == null
                        ? const Text('Please select a root cause first.', style: TextStyle(color: AppTheme.textMuted))
                        : Column(
                            children: _selectedHypothesis!.fixes
                                .map((f) => _optionCard(
                                      title: f.description,
                                      selected: _selectedFix == f,
                                      onTap: () => setState(() => _selectedFix = f),
                                    ))
                                .toList(),
                          ),
                    isActive: _currentStep >= 1,
                  ),
                  Step(
                    title: const Text('Review & Deploy'),
                    subtitle: const Text('Confirm your decision'),
                    content: GlassCard(
                      accent: AppTheme.primary,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('ROOT CAUSE', style: TextStyle(color: AppTheme.textMuted, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
                          const SizedBox(height: 4),
                          Text(_selectedHypothesis?.title ?? 'None selected', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 16),
                          const Text('FIX', style: TextStyle(color: AppTheme.textMuted, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
                          const SizedBox(height: 4),
                          Text(_selectedFix?.description ?? 'None selected', style: const TextStyle(color: AppTheme.textPrimary)),
                          const SizedBox(height: 16),
                          const Text('Deploy this fix to resolve the incident.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                        ],
                      ),
                    ),
                    isActive: _currentStep >= 2,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
