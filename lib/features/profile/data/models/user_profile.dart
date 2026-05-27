class UserProfile {
  final String id;
  final String name;
  final int level;
  final int xp;
  final int streak;
  final int dailyChallengeStreak;
  final DateTime? lastDailySolvedAt;
  final int logsViewed;
  final int incidentsSolved;
  final int perfectSolutions;

  const UserProfile({
    required this.id,
    required this.name,
    this.level = 1,
    this.xp = 0,
    this.streak = 0,
    this.dailyChallengeStreak = 0,
    this.lastDailySolvedAt,
    this.logsViewed = 0,
    this.incidentsSolved = 0,
    this.perfectSolutions = 0,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'],
      name: map['name'],
      level: map['level'],
      xp: map['xp'],
      streak: map['streak'],
      dailyChallengeStreak: map['dailyChallengeStreak'] ?? 0,
      lastDailySolvedAt: map['lastDailySolvedAt'] != null ? DateTime.parse(map['lastDailySolvedAt']) : null,
      logsViewed: map['logsViewed'] ?? 0,
      incidentsSolved: map['incidentsSolved'] ?? 0,
      perfectSolutions: map['perfectSolutions'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'level': level,
      'xp': xp,
      'streak': streak,
      'dailyChallengeStreak': dailyChallengeStreak,
      'lastDailySolvedAt': lastDailySolvedAt?.toIso8601String(),
      'logsViewed': logsViewed,
      'incidentsSolved': incidentsSolved,
      'perfectSolutions': perfectSolutions,
    };
  }

  UserProfile copyWith({
    String? id,
    String? name,
    int? level,
    int? xp,
    int? streak,
    int? dailyChallengeStreak,
    DateTime? lastDailySolvedAt,
    int? logsViewed,
    int? incidentsSolved,
    int? perfectSolutions,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      streak: streak ?? this.streak,
      dailyChallengeStreak: dailyChallengeStreak ?? this.dailyChallengeStreak,
      lastDailySolvedAt: lastDailySolvedAt ?? this.lastDailySolvedAt,
      logsViewed: logsViewed ?? this.logsViewed,
      incidentsSolved: incidentsSolved ?? this.incidentsSolved,
      perfectSolutions: perfectSolutions ?? this.perfectSolutions,
    );
  }
}