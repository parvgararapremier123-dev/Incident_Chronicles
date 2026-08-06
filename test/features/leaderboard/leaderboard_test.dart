import 'package:flutter_test/flutter_test.dart';
import 'package:incident_chronicles/features/leaderboard/providers/leaderboard_providers.dart';

void main() {
  group('computeReadinessScore', () {
    test('empty / brand-new stats yield a low neutral-ish score', () {
      final score = computeReadinessScore(const {
        'mttr': 0,
        'optimalRate': 0,
        'expertTags': 0,
        'avgPinned': 0,
        'perfectSolutions': 0,
      });
      // Only the neutral speed (0.5) contributes -> 0.5/5 * 100 = 10.
      expect(score, closeTo(10.0, 0.1));
    });

    test('a strong operator approaches 100', () {
      final score = computeReadinessScore(const {
        'mttr': 55, // faster than the 60s cap -> speed clamps to 1.0
        'optimalRate': 100,
        'expertTags': 5,
        'avgPinned': 3,
        'perfectSolutions': 10,
      });
      expect(score, closeTo(100.0, 0.1));
    });

    test('score increases monotonically with precision', () {
      double scoreWith(num optimalRate) => computeReadinessScore({
            'mttr': 120,
            'optimalRate': optimalRate,
            'expertTags': 2,
            'avgPinned': 1,
            'perfectSolutions': 3,
          });
      expect(scoreWith(80), greaterThan(scoreWith(20)));
    });

    test('score stays within 0-100 for out-of-range inputs', () {
      final score = computeReadinessScore(const {
        'mttr': 5, // very fast
        'optimalRate': 250, // nonsense high
        'expertTags': 99,
        'avgPinned': 50,
        'perfectSolutions': 500,
      });
      expect(score, lessThanOrEqualTo(100.0));
      expect(score, greaterThanOrEqualTo(0.0));
    });
  });
}
