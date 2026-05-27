import 'package:flutter_test/flutter_test.dart';
import 'package:incident_chronicles/features/hypothesis/domain/outcome_engine.dart';

void main() {
  group('OutcomeEngine', () {
    late OutcomeEngine engine;

    setUp(() {
      engine = OutcomeEngine();
    });

    test('calculateOutcome should return Success and high score for correct hypothesis and fix', () {
      final result = engine.calculateOutcome(
        incidentId: 'inc_1',
        timeSpentSeconds: 120,
        selectedHypothesisId: 'hyp_correct',
        selectedFixId: 'fix_correct',
        correctHypothesisId: 'hyp_correct',
        correctFixId: 'fix_correct',
        logsExaminedCount: 60,
        evidencePinnedCount: 0,
      );

      expect(result.score, 100);
      expect(result.status, 'Success');
      expect(result.xpEarned, 150); // 100 base + 50 perfect bonus
    });

    test('calculateOutcome should apply efficiency bonus if logsExaminedCount is under 50 and score is 100', () {
      final result = engine.calculateOutcome(
        incidentId: 'inc_1',
        timeSpentSeconds: 120,
        selectedHypothesisId: 'hyp_correct',
        selectedFixId: 'fix_correct',
        correctHypothesisId: 'hyp_correct',
        correctFixId: 'fix_correct',
        logsExaminedCount: 40,
        evidencePinnedCount: 0,
      );

      expect(result.score, 100);
      expect(result.xpEarned, 175); // 100 base + 50 perfect + 25 efficiency
    });

    test('calculateOutcome should return Partial and medium score for correct hypothesis but wrong fix', () {
      final result = engine.calculateOutcome(
        incidentId: 'inc_1',
        timeSpentSeconds: 120,
        selectedHypothesisId: 'hyp_correct',
        selectedFixId: 'fix_wrong',
        correctHypothesisId: 'hyp_correct',
        correctFixId: 'fix_correct',
        logsExaminedCount: 60,
        evidencePinnedCount: 0,
      );

      expect(result.score, 66);
      expect(result.status, 'Partial');
      expect(result.xpEarned, 50); // Base partial xp
    });

    test('calculateOutcome should return Failure and low score for incorrect hypothesis', () {
      final result = engine.calculateOutcome(
        incidentId: 'inc_1',
        timeSpentSeconds: 120,
        selectedHypothesisId: 'hyp_wrong',
        selectedFixId: 'fix_wrong',
        correctHypothesisId: 'hyp_correct',
        correctFixId: 'fix_correct',
        logsExaminedCount: 60,
        evidencePinnedCount: 0,
      );

      expect(result.score, 33);
      expect(result.status, 'Failure');
      expect(result.xpEarned, 10); // Base failure xp
    });

    test('calculateOutcome should apply evidence bonus if evidence was pinned', () {
      final result = engine.calculateOutcome(
        incidentId: 'inc_1',
        timeSpentSeconds: 120,
        selectedHypothesisId: 'hyp_wrong',
        selectedFixId: 'fix_wrong',
        correctHypothesisId: 'hyp_correct',
        correctFixId: 'fix_correct',
        logsExaminedCount: 60,
        evidencePinnedCount: 2,
      );

      expect(result.xpEarned, 25); // 10 base + 15 evidence bonus
    });
  });
}
