import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:incident_chronicles/features/seasons/providers/daily_challenge_provider.dart';
import 'package:incident_chronicles/features/seasons/providers/season_providers.dart';
import 'package:incident_chronicles/features/seasons/data/models/season.dart';
import 'package:incident_chronicles/features/seasons/data/models/incident.dart';
import 'package:incident_chronicles/features/seasons/data/models/tag.dart';

void main() {
  group('DailyChallengeProvider', () {
    test('returns empty challenge if no seasons exist', () async {
      final container = ProviderContainer(
        overrides: [
          seasonsProvider.overrideWith((ref) => []),
        ],
      );
      
      final challenge = await container.read(dailyChallengeProvider.future);
      expect(challenge.title, 'Daily Challenge');
      expect(challenge.incident, isNull);
    });

    test('returns a valid challenge from available seasons', () async {
      final mockIncident = Incident(
        id: 'inc_mock',
        title: 'Mock Title',
        description: 'Mock Desc',
        severity: 'LOW',
        seasonId: 's1',
        status: 'open',
        tags: [Tag(id: 'tag_db', name: 'Database')],
        isBoss: true,
      );

      final mockSeason = Season(
        id: 's1',
        title: 'Season 1',
        description: 'Desc',
        difficulty: 'Easy',
        isLocked: false,
        incidents: [mockIncident],
      );

      final container = ProviderContainer(
        overrides: [
          seasonsProvider.overrideWith((ref) => [mockSeason]),
        ],
      );
      
      final challenge = await container.read(dailyChallengeProvider.future);
      
      // Depending on the day of the week, the title changes, 
      // but it should always pick the only available incident in this mocked scenario.
      expect(challenge.incident, isNotNull);
      expect(challenge.incident!.id, 'inc_mock');
      expect(challenge.title, isNotEmpty);
    });
  });
}
