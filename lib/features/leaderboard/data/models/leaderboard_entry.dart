/// A single row in the Global Readiness Leaderboard.
///
/// Competitor rows are mock data (see `leaderboard_providers.dart`); the
/// current user's row is computed from their real attempt history so their
/// ranking moves as they resolve incidents.
class LeaderboardEntry {
  final int rank;
  final String name;
  final String title;
  final int level;
  final int xp;

  /// Composite operational readiness score, 0-100.
  final double readinessScore;
  final bool isCurrentUser;

  const LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.title,
    required this.level,
    required this.xp,
    required this.readinessScore,
    this.isCurrentUser = false,
  });

  LeaderboardEntry copyWith({int? rank, bool? isCurrentUser}) {
    return LeaderboardEntry(
      rank: rank ?? this.rank,
      name: name,
      title: title,
      level: level,
      xp: xp,
      readinessScore: readinessScore,
      isCurrentUser: isCurrentUser ?? this.isCurrentUser,
    );
  }
}
