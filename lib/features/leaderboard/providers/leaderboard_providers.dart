import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../profile/providers/profile_providers.dart';
import '../data/models/leaderboard_entry.dart';

/// Converts the raw user stats map (as produced by
/// `UserRepository.getUserStats`) into a single 0-100 operational readiness
/// score. Uses the same five dimensions the profile radar chart visualizes so
/// the leaderboard and the radar tell a consistent story.
double computeReadinessScore(Map<String, dynamic> stats) {
  final double rawMttr = (stats['mttr'] ?? 0).toDouble();
  // Speed: faster resolution is better. Unknown (0) counts as neutral.
  double speed;
  if (rawMttr == 0) {
    speed = 0.5;
  } else {
    speed = (1.0 - (rawMttr - 60) / 240).clamp(0.2, 1.0);
  }

  final double precision = ((stats['optimalRate'] ?? 0) / 100.0).clamp(0.0, 1.0);
  final double breadth = ((stats['expertTags'] ?? 0) / 5.0).clamp(0.0, 1.0);
  final double depth = ((stats['avgPinned'] ?? 0) / 3.0).clamp(0.0, 1.0);
  final double reliability = ((stats['perfectSolutions'] ?? 0) / 10.0).clamp(0.0, 1.0);

  final double composite =
      (speed + precision + breadth + depth + reliability) / 5.0;
  return double.parse((composite * 100).toStringAsFixed(1));
}

/// A fixed roster of mock competitors. Deterministic so the board is stable
/// between rebuilds. Scores span the full range so a strong player can climb
/// to the top and a new player starts near the bottom.
const List<LeaderboardEntry> _mockRoster = [
  LeaderboardEntry(rank: 0, name: 'Ada "Root" Okonkwo', title: 'Principal SRE', level: 24, xp: 61200, readinessScore: 98.4),
  LeaderboardEntry(rank: 0, name: 'Kenji Tanaka', title: 'Staff Reliability Eng', level: 22, xp: 54800, readinessScore: 95.1),
  LeaderboardEntry(rank: 0, name: 'Mira Sørensen', title: 'Incident Commander', level: 21, xp: 51000, readinessScore: 92.7),
  LeaderboardEntry(rank: 0, name: 'Diego Fuentes', title: 'Senior SRE', level: 19, xp: 45600, readinessScore: 89.3),
  LeaderboardEntry(rank: 0, name: 'Priya Nair', title: 'Platform Lead', level: 18, xp: 42100, readinessScore: 86.0),
  LeaderboardEntry(rank: 0, name: 'Oluwaseun Bello', title: 'Senior SRE', level: 17, xp: 39400, readinessScore: 82.5),
  LeaderboardEntry(rank: 0, name: 'Lena Vogt', title: 'DevOps Engineer', level: 16, xp: 36000, readinessScore: 78.9),
  LeaderboardEntry(rank: 0, name: 'Sam Whitfield', title: 'On-Call Veteran', level: 15, xp: 33200, readinessScore: 74.2),
  LeaderboardEntry(rank: 0, name: 'Yara Haddad', title: 'Backend Engineer', level: 13, xp: 28800, readinessScore: 69.5),
  LeaderboardEntry(rank: 0, name: 'Tomás Alvarez', title: 'Reliability Eng', level: 12, xp: 25100, readinessScore: 64.1),
  LeaderboardEntry(rank: 0, name: 'Grace Liu', title: 'DevOps Engineer', level: 10, xp: 21000, readinessScore: 58.7),
  LeaderboardEntry(rank: 0, name: 'Noah Berg', title: 'Backend Engineer', level: 9, xp: 17600, readinessScore: 52.3),
  LeaderboardEntry(rank: 0, name: 'Fatima Zahra', title: 'Junior SRE', level: 7, xp: 13400, readinessScore: 45.8),
  LeaderboardEntry(rank: 0, name: 'Ivan Petrov', title: 'Junior SRE', level: 5, xp: 9200, readinessScore: 38.4),
  LeaderboardEntry(rank: 0, name: 'Chloe Martin', title: 'Support Engineer', level: 3, xp: 5100, readinessScore: 29.6),
];

/// Builds the global leaderboard: the mock roster with the real user spliced in
/// and ranked by readiness score (descending).
final leaderboardProvider = FutureProvider.family<List<LeaderboardEntry>, String>((ref, userId) async {
  final stats = await ref.watch(userStatsProvider(userId).future);
  final profile = await ref.watch(userProfileProvider(userId).future);

  final score = stats.isEmpty ? 0.0 : computeReadinessScore(stats);

  final me = LeaderboardEntry(
    rank: 0,
    name: profile?.name ?? 'You',
    title: 'Investigator',
    level: profile?.level ?? 1,
    xp: profile?.xp ?? 0,
    readinessScore: score,
    isCurrentUser: true,
  );

  final entries = <LeaderboardEntry>[..._mockRoster, me];
  entries.sort((a, b) {
    final byScore = b.readinessScore.compareTo(a.readinessScore);
    if (byScore != 0) return byScore;
    return b.xp.compareTo(a.xp); // tie-break by XP
  });

  return [
    for (int i = 0; i < entries.length; i++) entries[i].copyWith(rank: i + 1),
  ];
});

/// Convenience: the current user's rank/entry, or null while loading.
final currentUserRankProvider = FutureProvider.family<LeaderboardEntry?, String>((ref, userId) async {
  final board = await ref.watch(leaderboardProvider(userId).future);
  for (final e in board) {
    if (e.isCurrentUser) return e;
  }
  return null;
});
