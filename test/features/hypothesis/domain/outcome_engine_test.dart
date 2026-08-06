import 'package:flutter_test/flutter_test.dart';
import 'package:incident_chronicles/features/hypothesis/domain/outcome_engine.dart';
import 'package:incident_chronicles/features/hypothesis/data/models/fix.dart';
import 'package:incident_chronicles/features/seasons/data/models/incident.dart';

/// Builds a minimal incident. Pass [configs] / [criticalLogIds] to exercise
/// the infra-optimality and evidence-accuracy branches of the engine.
Incident _incident({
  List<InfraConfig> configs = const [],
  List<String> criticalLogIds = const [],
}) {
  return Incident(
    id: 'inc_1',
    title: 'Test Incident',
    description: 'A synthetic incident for unit testing.',
    severity: 'HIGH',
    seasonId: 's1',
    status: 'open',
    correctHypothesisId: 'hyp_correct',
    correctFixId: 'fix_optimal',
    configs: configs,
    criticalLogIds: criticalLogIds,
  );
}

Fix _fix({
  String id = 'fix_optimal',
  bool stabilizes = true,
  bool isOptimal = true,
}) {
  return Fix(
    id: id,
    hypothesisId: 'hyp_correct',
    description: 'A test fix.',
    stabilizes: stabilizes,
    isOptimal: isOptimal,
    consequenceDescription: 'Consequence.',
  );
}

InfraConfig _config({required double current, required double optMin, required double optMax}) {
  return InfraConfig(
    id: 'cfg_1',
    name: 'Test Config',
    currentValue: current,
    min: 0,
    max: 1000,
    optimalMin: optMin,
    optimalMax: optMax,
  );
}

void main() {
  group('OutcomeEngine', () {
    late OutcomeEngine engine;

    setUp(() {
      engine = OutcomeEngine();
    });

    test('correct hypothesis + optimal fix yields Success, score 100, full XP', () {
      final result = engine.calculateOutcome(
        incident: _incident(),
        timeSpentSeconds: 120,
        detectionTimeSeconds: 15,
        pinnedLogIds: const [],
        userConfigs: const {},
        selectedHypothesisId: 'hyp_correct',
        selectedFix: _fix(),
        logsExaminedCount: 40,
      );

      expect(result.status, 'Success');
      expect(result.score, 100);
      expect(result.isOptimal, isTrue);
      expect(result.evidenceScore, 100);
      expect(result.infraOptimalityScore, 100);
      // 100 base + 50 optimal + 20 evidence + 20 infra (all defaults optimal).
      expect(result.xpEarned, 190);
    });

    test('sub-optimal infra config does NOT reduce the correctness score', () {
      final result = engine.calculateOutcome(
        incident: _incident(configs: [_config(current: 10, optMin: 100, optMax: 200)]),
        timeSpentSeconds: 120,
        detectionTimeSeconds: 15,
        pinnedLogIds: const [],
        userConfigs: const {'cfg_1': 10}, // outside optimal range
        selectedHypothesisId: 'hyp_correct',
        selectedFix: _fix(),
        logsExaminedCount: 40,
      );

      // The answer was correct+optimal, so the headline score stays 100.
      // Infra is reported for feedback but only affects the (missed) bonus.
      expect(result.status, 'Success');
      expect(result.infraOptimalityScore, 0);
      expect(result.score, 100);
      expect(result.isOptimal, isTrue);
      // 100 base + 50 optimal + 20 evidence, NO infra bonus (infra not optimal).
      expect(result.xpEarned, 170);
    });

    test('correct hypothesis but sub-optimal fix yields Partial, score 66', () {
      final result = engine.calculateOutcome(
        incident: _incident(),
        timeSpentSeconds: 120,
        detectionTimeSeconds: 15,
        pinnedLogIds: const [],
        userConfigs: const {},
        selectedHypothesisId: 'hyp_correct',
        selectedFix: _fix(id: 'fix_temp', stabilizes: true, isOptimal: false),
        logsExaminedCount: 40,
      );

      expect(result.status, 'Partial');
      expect(result.score, 66);
      // baseXP 60 + 20 evidence + 20 infra (no optimal-fix bonus).
      expect(result.xpEarned, 100);
    });

    test('wrong hypothesis yields Failure, score 33, no evidence bonus', () {
      final result = engine.calculateOutcome(
        incident: _incident(),
        timeSpentSeconds: 120,
        detectionTimeSeconds: 15,
        pinnedLogIds: const [],
        userConfigs: const {},
        selectedHypothesisId: 'hyp_wrong',
        selectedFix: _fix(id: 'fix_wrong'),
        logsExaminedCount: 40,
      );

      expect(result.status, 'Failure');
      expect(result.score, 33);
      expect(result.xpEarned, 20); // base failure XP only
    });

    test('no fix applied yields Failure, score 0, no XP', () {
      final result = engine.calculateOutcome(
        incident: _incident(),
        timeSpentSeconds: 120,
        detectionTimeSeconds: 15,
        pinnedLogIds: const [],
        userConfigs: const {},
        selectedHypothesisId: 'hyp_correct',
        selectedFix: null,
        logsExaminedCount: 40,
      );

      expect(result.status, 'Failure');
      expect(result.score, 0);
      expect(result.xpEarned, 0);
    });

    test('evidence score reflects fraction of critical logs pinned', () {
      final incident = _incident(criticalLogIds: const ['inc_1_log_4', 'inc_1_log_5']);

      final full = engine.calculateOutcome(
        incident: incident,
        timeSpentSeconds: 120,
        detectionTimeSeconds: 15,
        pinnedLogIds: const ['inc_1_log_4', 'inc_1_log_5'],
        userConfigs: const {},
        selectedHypothesisId: 'hyp_correct',
        selectedFix: _fix(),
        logsExaminedCount: 40,
      );
      expect(full.evidenceScore, 100);
      expect(full.xpEarned, 190); // 100 + 50 optimal + 20 evidence + 20 infra

      final none = engine.calculateOutcome(
        incident: incident,
        timeSpentSeconds: 120,
        detectionTimeSeconds: 15,
        pinnedLogIds: const [],
        userConfigs: const {},
        selectedHypothesisId: 'hyp_correct',
        selectedFix: _fix(),
        logsExaminedCount: 40,
      );
      expect(none.evidenceScore, 0);
      expect(none.xpEarned, 170); // no evidence bonus (evidenceScore < 80); infra still optimal
    });
  });
}
