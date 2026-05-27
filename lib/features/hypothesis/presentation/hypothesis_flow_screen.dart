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

            return Scaffold(
              appBar: AppBar(title: Text('Solve: ${incident.title}')),
              body: Stepper(
                currentStep: _currentStep,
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
                    content: Column(
                      children: hypotheses.map((h) => ListTile(
                        leading: Radio<Hypothesis>(
                          // ignore: deprecated_member_use
                          value: h,
                          // ignore: deprecated_member_use
                          groupValue: _selectedHypothesis,
                          // ignore: deprecated_member_use
                          onChanged: (val) => setState(() {
                            _selectedHypothesis = val;
                            _selectedFix = null;
                          }),
                        ),
                        title: Text(h.title),
                        subtitle: Text(h.description),
                        onTap: () => setState(() {
                          _selectedHypothesis = h;
                          _selectedFix = null;
                        }),
                      )).toList(),
                    ),
                    isActive: _currentStep >= 0,
                  ),
                  Step(
                    title: const Text('Mitigation / Fix'),
                    content: _selectedHypothesis == null
                        ? const Text('Please select a hypothesis first.')
                        : Column(
                            children: _selectedHypothesis!.fixes.map((f) => ListTile(
                              leading: Radio<Fix>(
                                // ignore: deprecated_member_use
                                value: f,
                                // ignore: deprecated_member_use
                                groupValue: _selectedFix,
                                // ignore: deprecated_member_use
                                onChanged: (val) => setState(() => _selectedFix = val),
                              ),
                              title: Text(f.description),
                              onTap: () => setState(() => _selectedFix = f),
                            )).toList(),
                          ),
                    isActive: _currentStep >= 1,
                  ),
                  Step(
                    title: const Text('Review & Submit'),
                    content: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Selected Cause: ${_selectedHypothesis?.title ?? "None"}'),
                        Text('Selected Fix: ${_selectedFix?.description ?? "None"}'),
                        const SizedBox(height: 16),
                        const Text('Are you sure you want to deploy this fix?'),
                      ],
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
