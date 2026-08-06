import '../data/models/fix.dart';
import '../../seasons/data/models/incident.dart';

class OutcomeResult {
  final String incidentId;
  final int timeSpentSeconds;
  final int? detectionTimeSeconds;
  final double evidenceScore;
  final double infraOptimalityScore;
  final int score;
  final String status; // Success, Partial, Failure
  final String feedback;
  final int xpEarned;
  final bool isOptimal;

  OutcomeResult({
    required this.incidentId,
    required this.timeSpentSeconds,
    this.detectionTimeSeconds,
    required this.evidenceScore,
    required this.infraOptimalityScore,
    required this.score,
    required this.status,
    required this.feedback,
    required this.xpEarned,
    this.isOptimal = false,
  });
}

class OutcomeEngine {
  OutcomeResult calculateOutcome({
    required Incident incident,
    required int timeSpentSeconds,
    required int? detectionTimeSeconds,
    required List<String> pinnedLogIds,
    required Map<String, double> userConfigs,
    required String selectedHypothesisId,
    required Fix? selectedFix,
    required int logsExaminedCount,
  }) {
    int score = 0;
    String status;
    String feedback;
    int baseXP = 100;
    int bonusXP = 0;
    bool isOptimal = false;

    // 1. Calculate Evidence Score (did they pin the critical logs authored in JSON?)
    double evidenceScore = 0;
    if (incident.criticalLogIds.isNotEmpty) {
      int matched = incident.criticalLogIds.where((id) => pinnedLogIds.contains(id)).length;
      evidenceScore = (matched / incident.criticalLogIds.length) * 100;
    } else {
      evidenceScore = 100; // No critical logs defined
    }

    // 2. Calculate Infra Optimality Score
    double infraScore = 0;
    if (incident.configs.isNotEmpty) {
      int optimalCount = 0;
      for (var config in incident.configs) {
        double val = userConfigs[config.id] ?? config.currentValue;
        if (val >= config.optimalMin && val <= config.optimalMax) {
          optimalCount++;
        }
      }
      infraScore = (optimalCount / incident.configs.length) * 100;
    } else {
      infraScore = 100; // No configs to tune
    }

    // 3. Core correctness — the headline score depends ONLY on the answer, so
    //    it is fully predictable: the same choice always yields the same score.
    if (selectedFix == null) {
      status = 'Failure';
      feedback = 'No fix was applied. The system is still in a critical state.';
      score = 0;
      baseXP = 0;
    } else if (selectedHypothesisId != incident.correctHypothesisId) {
      status = 'Failure';
      feedback = 'Incorrect root cause. The fix targeted the wrong problem, so the underlying issue is unresolved.';
      score = 33;
      baseXP = 20;
    } else if (selectedFix.stabilizes && selectedFix.isOptimal) {
      status = 'Success';
      feedback = selectedFix.consequenceDescription ?? 'Excellent work! You identified the root cause and applied the optimal fix.';
      score = 100;
      isOptimal = true;
      baseXP = 100;
    } else if (selectedFix.stabilizes) {
      status = 'Partial';
      feedback = selectedFix.consequenceDescription ?? 'The system stabilized, but the fix you applied was sub-optimal.';
      score = 66;
      baseXP = 60;
    } else {
      status = 'Failure';
      feedback = selectedFix.consequenceDescription ?? 'The fix failed to stabilize the system.';
      score = 33;
      baseXP = 20;
    }

    // 4. Bonuses — these only ADD XP for good investigative habits; they never
    //    reduce the correctness score. Evidence (pinning the critical logs) and
    //    infra tuning are rewarded, not silently penalised.
    if (status != 'Failure') {
      if (isOptimal) bonusXP += 50; // chose the optimal fix
      if (evidenceScore >= 80) bonusXP += 20; // pinned the critical evidence
      if (infraScore >= 100) bonusXP += 20; // left the infra configured well
    }

    return OutcomeResult(
      incidentId: incident.id,
      timeSpentSeconds: timeSpentSeconds,
      detectionTimeSeconds: detectionTimeSeconds,
      evidenceScore: evidenceScore,
      infraOptimalityScore: infraScore,
      score: score,
      status: status,
      feedback: feedback,
      xpEarned: baseXP + bonusXP,
      isOptimal: isOptimal,
    );
  }
}

