import 'package:sqflite/sqflite.dart';
import '../../../../core/database/database_provider.dart';
import '../models/user_profile.dart';
import '../models/badge.dart';
import '../models/user_mastery.dart';

class UserRepository {
  final DatabaseProvider _dbProvider;

  UserRepository({DatabaseProvider? dbProvider})
      : _dbProvider = dbProvider ?? DatabaseProvider.instance;

  Future<UserProfile?> getUser(String userId) async {
    final db = await _dbProvider.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );

    if (maps.isNotEmpty) {
      return UserProfile.fromMap(maps.first);
    }
    return null;
  }

  Future<void> updateUser(UserProfile user) async {
    final db = await _dbProvider.database;
    await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<List<Badge>> getBadgesWithStatus(String userId) async {
    final db = await _dbProvider.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT b.*, ub.unlockedAt as userUnlockedAt
      FROM badges b
      LEFT JOIN user_badges ub ON b.id = ub.badgeId AND ub.userId = ?
    ''', [userId]);

    return List.generate(maps.length, (i) {
      return Badge.fromMap(maps[i]);
    });
  }

  Future<Map<String, dynamic>> getUserStats(String userId) async {
    final db = await _dbProvider.database;
    
    // Get basic user profile stats
    final userResult = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );
    
    if (userResult.isEmpty) return {};
    
    final user = UserProfile.fromMap(userResult.first);
    
    // Get average accuracy and MTTR from attempts
    final attemptsResult = await db.rawQuery('''
      SELECT 
        AVG(stars) as avgStars,
        AVG(timeSpentSeconds) as mttr,
        COUNT(CASE WHEN stars = 3 THEN 1 END) * 100.0 / COUNT(*) as optimalRate,
        COUNT(*) as totalAttempts
      FROM attempts
      WHERE userId = ? AND completedAt IS NOT NULL
    ''', [userId]);
    
    double avgAccuracy = 0;
    double mttr = 0;
    double optimalRate = 0;
    if (attemptsResult.isNotEmpty && attemptsResult.first['avgStars'] != null) {
      avgAccuracy = ((attemptsResult.first['avgStars'] as num).toDouble() / 3.0) * 100;
      mttr = (attemptsResult.first['mttr'] as num).toDouble();
      optimalRate = (attemptsResult.first['optimalRate'] as num).toDouble();
    }

    // Knowledge Breadth: Count tags with success rate > 75%
    final masteryResult = await db.rawQuery('''
      SELECT COUNT(*) as expertTags
      FROM user_mastery
      WHERE userId = ? AND (successfulAttempts * 1.0 / totalAttempts) >= 0.75
    ''', [userId]);
    int expertTags = masteryResult.isNotEmpty ? (masteryResult.first['expertTags'] as int) : 0;
    
    // Investigation Depth: Average pinned logs per incident
    final pinnedResult = await db.rawQuery('''
      SELECT COUNT(*) * 1.0 / (SELECT COUNT(DISTINCT incidentId) FROM attempts WHERE userId = ?) as avgPinned
      FROM log_entries
      WHERE pinned = 1 AND incidentId IN (SELECT incidentId FROM attempts WHERE userId = ?)
    ''', [userId, userId]);
    double avgPinned = pinnedResult.isNotEmpty && pinnedResult.first['avgPinned'] != null 
        ? (pinnedResult.first['avgPinned'] as num).toDouble() 
        : 0.0;
    
    return {
      'incidentsSolved': user.incidentsSolved,
      'avgAccuracy': avgAccuracy,
      'streak': user.streak,
      'logsViewed': user.logsViewed,
      'xp': user.xp,
      'level': user.level,
      'perfectSolutions': user.perfectSolutions,
      'mttr': mttr,
      'optimalRate': optimalRate,
      'expertTags': expertTags,
      'avgPinned': avgPinned,
    };
  }

  Future<void> saveAttemptAndUpdateMastery({
    required String userId,
    required String incidentId,
    required bool isSuccess,
    bool isOptimal = true,
    bool isDaily = false,
    required int timeSpentSeconds,
    required int xpEarned,
  }) async {
    final db = await _dbProvider.database;
    await db.transaction((txn) async {
      // Save attempt
      await txn.insert('attempts', {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'userId': userId,
        'incidentId': incidentId,
        'startedAt': DateTime.now().subtract(Duration(seconds: timeSpentSeconds)).toIso8601String(),
        'completedAt': DateTime.now().toIso8601String(),
        'timeSpentSeconds': timeSpentSeconds,
        'xpEarned': xpEarned,
        'stars': !isSuccess ? 1 : (isOptimal ? 3 : 2),
      });

      // Update incident status if successful
      if (isSuccess) {
        await txn.update(
          'incidents',
          {'status': 'resolved'},
          where: 'id = ?',
          whereArgs: [incidentId],
        );
      }

      // Get tags for the incident
      final List<Map<String, dynamic>> tagsData = await txn.query(
        'incident_tags',
        columns: ['tagId'],
        where: 'incidentId = ?',
        whereArgs: [incidentId],
      );

      for (final row in tagsData) {
        final tagId = row['tagId'] as String;

        // Upsert mastery
        final existingMastery = await txn.query(
          'user_mastery',
          where: 'userId = ? AND tagId = ?',
          whereArgs: [userId, tagId],
        );

        if (existingMastery.isEmpty) {
          await txn.insert('user_mastery', {
            'userId': userId,
            'tagId': tagId,
            'totalAttempts': 1,
            'successfulAttempts': isSuccess ? 1 : 0,
          });
        } else {
          final currentTotal = int.parse(existingMastery.first['totalAttempts'].toString());
          final currentSuccess = int.parse(existingMastery.first['successfulAttempts'].toString());
          
          await txn.update(
            'user_mastery',
            {
              'totalAttempts': currentTotal + 1,
              'successfulAttempts': currentSuccess + (isSuccess ? 1 : 0),
            },
            where: 'userId = ? AND tagId = ?',
            whereArgs: [userId, tagId],
          );
        }
      }

      // Boss Speedrunner logic
      final incidentResult = await txn.query('incidents', where: 'id = ?', whereArgs: [incidentId]);
      if (incidentResult.isNotEmpty && isSuccess && isOptimal) {
        final incidentRow = incidentResult.first;
        final isBoss = incidentRow['isBoss'] == 1;
        final timeThreshold = incidentRow['timeThreshold'] != null ? int.parse(incidentRow['timeThreshold'].toString()) : null;
        
        if (isBoss && timeThreshold != null && timeSpentSeconds <= timeThreshold) {
          await txn.insert(
            'user_badges',
            {
              'userId': userId,
              'badgeId': 'badge_speedrunner',
              'unlockedAt': DateTime.now().toIso8601String(),
            },
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
      }
      
      // Update user XP, streaks, and solved counts
      final userResult = await txn.query('users', where: 'id = ?', whereArgs: [userId]);
      if (userResult.isNotEmpty) {
        final user = UserProfile.fromMap(userResult.first);
        final newXp = user.xp + xpEarned;
        final newSolved = user.incidentsSolved + (isSuccess ? 1 : 0);
        
        int newPerfect = user.perfectSolutions;
        int newStreak = user.streak;

        if (isSuccess && isOptimal) {
          newPerfect++;
          newStreak++;
        } else if (!isSuccess) {
          newStreak = 0;
        }

        // Daily Challenge logic
        int newDailyStreak = user.dailyChallengeStreak;
        DateTime? lastDaily = user.lastDailySolvedAt;
        if (isDaily && isSuccess) {
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          
          if (lastDaily == null) {
            newDailyStreak = 1;
          } else {
            final lastDate = DateTime(lastDaily.year, lastDaily.month, lastDaily.day);
            final diff = today.difference(lastDate).inDays;
            if (diff == 1) {
              newDailyStreak++;
            } else if (diff > 1) {
              newDailyStreak = 1;
            }
            // if diff == 0, already solved today, streak stays same
          }
          lastDaily = now;
        }
        
        await txn.update(
          'users',
          {
            'xp': newXp,
            'incidentsSolved': newSolved,
            'perfectSolutions': newPerfect,
            'streak': newStreak,
            'dailyChallengeStreak': newDailyStreak,
            'lastDailySolvedAt': lastDaily?.toIso8601String(),
            'level': (newXp / 1000).floor() + 1,
          },
          where: 'id = ?',
          whereArgs: [userId],
        );
      }
    });
  }

  Future<List<UserMastery>> getUserMastery(String userId) async {
    final db = await _dbProvider.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT um.*, t.name as tagName
      FROM user_mastery um
      JOIN tags t ON um.tagId = t.id
      WHERE um.userId = ?
    ''', [userId]);

    return List.generate(maps.length, (i) {
      return UserMastery.fromJson(maps[i]);
    });
  }

  Future<void> unlockBadge(String userId, String badgeId) async {
    final db = await _dbProvider.database;
    await db.insert(
      'user_badges',
      {
        'userId': userId,
        'badgeId': badgeId,
        'unlockedAt': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<Badge>> getAllBadges() async {
    final db = await _dbProvider.database;
    final List<Map<String, dynamic>> maps = await db.query('badges');

    return List.generate(maps.length, (i) {
      return Badge.fromMap(maps[i]);
    });
  }
}
