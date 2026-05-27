import 'package:flutter_test/flutter_test.dart';
import 'package:incident_chronicles/features/profile/data/models/user_mastery.dart';

void main() {
  group('UserMastery', () {
    test('accuracyPercentage should be 0.0 when totalAttempts is 0', () {
      final mastery = UserMastery(
        userId: 'user_1',
        tagId: 'tag_1',
        totalAttempts: 0,
        successfulAttempts: 0,
      );

      expect(mastery.accuracyPercentage, 0.0);
    });

    test('accuracyPercentage should calculate correctly for partial success', () {
      final mastery = UserMastery(
        userId: 'user_1',
        tagId: 'tag_1',
        totalAttempts: 10,
        successfulAttempts: 5,
      );

      expect(mastery.accuracyPercentage, 50.0);
    });

    test('accuracyPercentage should calculate correctly for perfect success', () {
      final mastery = UserMastery(
        userId: 'user_1',
        tagId: 'tag_1',
        totalAttempts: 5,
        successfulAttempts: 5,
      );

      expect(mastery.accuracyPercentage, 100.0);
    });

    test('accuracyPercentage should handle precision correctly', () {
      final mastery = UserMastery(
        userId: 'user_1',
        tagId: 'tag_1',
        totalAttempts: 3,
        successfulAttempts: 1,
      );

      expect(mastery.accuracyPercentage, closeTo(33.33, 0.01));
    });

    test('fromJson should parse string values to integers correctly', () {
      final json = {
        'userId': 'user_1',
        'tagId': 'tag_1',
        'tagName': 'Database',
        'totalAttempts': '10',
        'successfulAttempts': '7',
      };

      final mastery = UserMastery.fromJson(json);

      expect(mastery.userId, 'user_1');
      expect(mastery.tagId, 'tag_1');
      expect(mastery.tagName, 'Database');
      expect(mastery.totalAttempts, 10);
      expect(mastery.successfulAttempts, 7);
      expect(mastery.accuracyPercentage, 70.0);
    });
  });
}
