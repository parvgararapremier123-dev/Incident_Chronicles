class AppSchema {
  static const String usersTable = '''
    CREATE TABLE users (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      level INTEGER DEFAULT 1,
      xp INTEGER DEFAULT 0,
      streak INTEGER DEFAULT 0,
      dailyChallengeStreak INTEGER DEFAULT 0,
      lastDailySolvedAt TEXT,
      logsViewed INTEGER DEFAULT 0,
      incidentsSolved INTEGER DEFAULT 0,
      perfectSolutions INTEGER DEFAULT 0
    )
  ''';

  static const String seasonsTable = '''
    CREATE TABLE seasons (
      id TEXT PRIMARY KEY,
      title TEXT NOT NULL,
      description TEXT NOT NULL,
      difficulty TEXT NOT NULL,
      themeColor TEXT,
      isLocked INTEGER DEFAULT 1
    )
  ''';

  static const String incidentsTable = '''
    CREATE TABLE incidents (
      id TEXT PRIMARY KEY,
      title TEXT NOT NULL,
      description TEXT NOT NULL,
      severity TEXT NOT NULL,
      seasonId TEXT NOT NULL,
      skillCategory TEXT,
      baseDifficulty INTEGER DEFAULT 1,
      sequenceOrder INTEGER DEFAULT 0,
      averageTimeSeconds INTEGER,
      timeThreshold INTEGER,
      isBoss INTEGER DEFAULT 0,
      status TEXT DEFAULT 'open',
      correctHypothesisId TEXT,
      correctFixId TEXT,
      affectedServices TEXT,
      criticalLogIds TEXT,
      configs TEXT,
      FOREIGN KEY (seasonId) REFERENCES seasons(id)
    )
  ''';

  static const String incidentMetricsTable = '''
    CREATE TABLE incident_metrics (
      id TEXT PRIMARY KEY,
      incidentId TEXT NOT NULL,
      phase TEXT NOT NULL,
      latencyMs INTEGER,
      errorRate REAL,
      FOREIGN KEY (incidentId) REFERENCES incidents(id)
    )
  ''';

  static const String logEntriesTable = '''
    CREATE TABLE log_entries (
      id TEXT PRIMARY KEY,
      incidentId TEXT NOT NULL,
      timestamp TEXT NOT NULL,
      level TEXT NOT NULL,
      service TEXT NOT NULL,
      message TEXT NOT NULL,
      correlationId TEXT,
      pinned INTEGER DEFAULT 0,
      FOREIGN KEY (incidentId) REFERENCES incidents(id)
    )
  ''';

  static const String hypothesesTable = '''
    CREATE TABLE hypotheses (
      id TEXT PRIMARY KEY,
      incidentId TEXT NOT NULL,
      title TEXT NOT NULL,
      description TEXT NOT NULL,
      FOREIGN KEY (incidentId) REFERENCES incidents(id)
    )
  ''';

  static const String fixesTable = '''
    CREATE TABLE fixes (
      id TEXT PRIMARY KEY,
      hypothesisId TEXT NOT NULL,
      description TEXT NOT NULL,
      stabilizes INTEGER DEFAULT 1,
      isOptimal INTEGER DEFAULT 1,
      consequenceDescription TEXT,
      FOREIGN KEY (hypothesisId) REFERENCES hypotheses(id)
    )
  ''';

  static const String attemptsTable = '''
    CREATE TABLE attempts (
      id TEXT PRIMARY KEY,
      userId TEXT NOT NULL,
      incidentId TEXT NOT NULL,
      startedAt TEXT NOT NULL,
      completedAt TEXT,
      timeSpentSeconds INTEGER,
      selectedHypothesisId TEXT,
      selectedFixId TEXT,
      xpEarned INTEGER DEFAULT 0,
      stars INTEGER DEFAULT 0,
      FOREIGN KEY (userId) REFERENCES users(id),
      FOREIGN KEY (incidentId) REFERENCES incidents(id)
    )
  ''';

  static const String badgesTable = '''
    CREATE TABLE badges (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      description TEXT NOT NULL,
      icon TEXT NOT NULL,
      skillCategory TEXT,
      unlockCondition TEXT
    )
  ''';
  
  static const String userBadgesTable = '''
    CREATE TABLE user_badges (
      userId TEXT NOT NULL,
      badgeId TEXT NOT NULL,
      unlockedAt TEXT NOT NULL,
      PRIMARY KEY (userId, badgeId),
      FOREIGN KEY (userId) REFERENCES users(id),
      FOREIGN KEY (badgeId) REFERENCES badges(id)
    )
  ''';

  static const String tagsTable = '''
    CREATE TABLE tags (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL
    )
  ''';

  static const String incidentTagsTable = '''
    CREATE TABLE incident_tags (
      incidentId TEXT NOT NULL,
      tagId TEXT NOT NULL,
      PRIMARY KEY (incidentId, tagId),
      FOREIGN KEY (incidentId) REFERENCES incidents(id),
      FOREIGN KEY (tagId) REFERENCES tags(id)
    )
  ''';

  static const String userMasteryTable = '''
    CREATE TABLE user_mastery (
      userId TEXT NOT NULL,
      tagId TEXT NOT NULL,
      totalAttempts INTEGER DEFAULT 0,
      successfulAttempts INTEGER DEFAULT 0,
      PRIMARY KEY (userId, tagId),
      FOREIGN KEY (userId) REFERENCES users(id),
      FOREIGN KEY (tagId) REFERENCES tags(id)
    )
  ''';

  static const String userSettingsTable = '''
    CREATE TABLE user_settings (
      userId TEXT PRIMARY KEY,
      theme TEXT DEFAULT 'system',
      notificationsEnabled INTEGER DEFAULT 1,
      dailyGoal INTEGER DEFAULT 1,
      soundEnabled INTEGER DEFAULT 1,
      hapticsEnabled INTEGER DEFAULT 1,
      FOREIGN KEY (userId) REFERENCES users(id)
    )
  ''';

  static const String notesTable = '''
    CREATE TABLE notes (
      id TEXT PRIMARY KEY,
      userId TEXT NOT NULL,
      incidentId TEXT NOT NULL,
      content TEXT NOT NULL,
      updatedAt TEXT NOT NULL,
      FOREIGN KEY (userId) REFERENCES users(id),
      FOREIGN KEY (incidentId) REFERENCES incidents(id)
    )
  ''';

  static const List<String> allTables = [
    usersTable,
    seasonsTable,
    incidentsTable,
    incidentMetricsTable,
    logEntriesTable,
    hypothesesTable,
    fixesTable,
    attemptsTable,
    badgesTable,
    userBadgesTable,
    tagsTable,
    incidentTagsTable,
    userMasteryTable,
    userSettingsTable,
    notesTable,
  ];
}
