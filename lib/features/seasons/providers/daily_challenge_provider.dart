import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'season_providers.dart';
import '../data/models/incident.dart';

class DailyChallenge {
  final String title;
  final Incident? incident;

  DailyChallenge({required this.title, this.incident});
}

final dailyChallengeProvider = FutureProvider<DailyChallenge>((ref) async {
  final seasons = await ref.watch(seasonsProvider.future);
  
  if (seasons.isEmpty) {
    return DailyChallenge(title: 'Daily Challenge');
  }

  final allIncidents = seasons.expand((s) => s.incidents).toList();
  if (allIncidents.isEmpty) {
    return DailyChallenge(title: 'Daily Challenge');
  }

  final weekday = DateTime.now().weekday;
  
  // Monday (1): Configuration challenge
  if (weekday == DateTime.monday) {
    final candidates = allIncidents.where((i) => i.tags.any((t) => t.name == 'Configuration')).toList();
    if (candidates.isNotEmpty) {
      return DailyChallenge(title: 'Config Monday', incident: candidates.first);
    }
  }
  
  // Wednesday (3): Database challenge
  if (weekday == DateTime.wednesday) {
    final candidates = allIncidents.where((i) => i.tags.any((t) => t.name == 'Database')).toList();
    if (candidates.isNotEmpty) {
      return DailyChallenge(title: 'DB Wednesday', incident: candidates.first);
    }
  }

  // Friday (5) & Weekend (6, 7): Boss challenge
  if (weekday == DateTime.friday || weekday == DateTime.saturday || weekday == DateTime.sunday) {
    final candidates = allIncidents.where((i) => i.isBoss).toList();
    if (candidates.isNotEmpty) {
      return DailyChallenge(title: 'Weekend Boss', incident: candidates.first);
    }
  }

  // Fallback: Random (or seeded based on day of year)
  final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
  final index = dayOfYear % allIncidents.length;
  return DailyChallenge(title: 'Daily Challenge', incident: allIncidents[index]);
});
