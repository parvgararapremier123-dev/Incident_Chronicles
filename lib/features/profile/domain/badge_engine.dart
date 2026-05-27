import '../data/models/user_profile.dart';
import '../data/models/badge.dart';

class BadgeEngine {
  List<String> checkNewBadges({
    required UserProfile user,
    required List<Badge> currentlyUnlocked,
    required List<Badge> allBadges,
  }) {
    final List<String> newBadgeIds = [];
    final unlockedIds = currentlyUnlocked.map((b) => b.id).toSet();

    for (final badge in allBadges) {
      if (unlockedIds.contains(badge.id)) continue;

      bool shouldUnlock = false;
      switch (badge.id) {
        case 'badge_log_explorer':
          if (user.logsViewed >= 1000) shouldUnlock = true;
          break;
        case 'badge_latency_sleuth':
          // This would require tracking if the incident was a "latency" one
          // For now, let's say 3 perfect solutions as a proxy
          if (user.perfectSolutions >= 3) shouldUnlock = true;
          break;
        case 'badge_oncall_hero':
          if (user.perfectSolutions >= 5) shouldUnlock = true;
          break;
        case 'badge_architect':
          if (user.level >= 10) shouldUnlock = true;
          break;
      }

      if (shouldUnlock) {
        newBadgeIds.add(badge.id);
      }
    }

    return newBadgeIds;
  }
}
