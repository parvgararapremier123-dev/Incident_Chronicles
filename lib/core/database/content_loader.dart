import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

class ContentLoader {
  static Future<void> seedDatabase(DatabaseExecutor db) async {
    final String response = await rootBundle.loadString('assets/incidents.json');
    final data = await json.decode(response);

    // Seed Seasons
    for (var season in data['seasons']) {
      await db.insert('seasons', season, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    // Seed Tags
    for (var tag in data['tags']) {
      await db.insert('tags', tag, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    // Seed Badges
    for (var badge in data['badges']) {
      await db.insert('badges', badge, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    // Seed Incidents and related data
    for (var incident in data['incidents']) {
      final incidentId = incident['id'];
      
      // Insert Incident
      await db.insert('incidents', {
        'id': incidentId,
        'title': incident['title'],
        'description': incident['description'],
        'severity': incident['severity'],
        'seasonId': incident['seasonId'],
        'skillCategory': incident['skillCategory'],
        'baseDifficulty': incident['baseDifficulty'],
        'sequenceOrder': incident['sequenceOrder'],
        'averageTimeSeconds': incident['averageTimeSeconds'],
        'timeThreshold': incident['timeThreshold'],
        'isBoss': incident['isBoss'] ?? 0,
        'status': 'open',
        'correctHypothesisId': incident['correctHypothesisId'],
        'correctFixId': incident['correctFixId'],
        // These structured fields have no dedicated columns; persist them as
        // JSON so the repository can rehydrate the full Incident (infra configs,
        // critical evidence logs, affected services) for the dashboard/engine.
        'affectedServices': json.encode(incident['affectedServices'] ?? []),
        'criticalLogIds': json.encode(incident['criticalLogIds'] ?? []),
        'configs': json.encode(incident['configs'] ?? []),
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      // Insert Incident Metrics
      if (incident['metrics'] != null) {
        for (var metric in incident['metrics']) {
          await db.insert('incident_metrics', {
            'id': '${incidentId}_${metric['phase']}',
            'incidentId': incidentId,
            'phase': metric['phase'],
            'latencyMs': metric['latencyMs'],
            'errorRate': metric['errorRate'],
          }, conflictAlgorithm: ConflictAlgorithm.replace);
        }
      }

      // Insert Incident Tags
      if (incident['tags'] != null) {
        for (var tagId in incident['tags']) {
          await db.insert('incident_tags', {
            'incidentId': incidentId,
            'tagId': tagId,
          }, conflictAlgorithm: ConflictAlgorithm.replace);
        }
      }

      // Insert Logs
      if (incident['logs'] != null) {
        int logIdx = 0;
        for (var log in incident['logs']) {
          await db.insert('log_entries', {
            'id': '${incidentId}_log_$logIdx',
            'incidentId': incidentId,
            'timestamp': log['timestamp'],
            'level': log['level'],
            'service': log['service'],
            'message': log['message'],
            'correlationId': log['correlationId'],
            'pinned': 0,
          }, conflictAlgorithm: ConflictAlgorithm.replace);
          logIdx++;
        }
      }

      // Insert Hypotheses and Fixes
      if (incident['hypotheses'] != null) {
        for (var hypothesis in incident['hypotheses']) {
          final hypothesisId = hypothesis['id'];
          await db.insert('hypotheses', {
            'id': hypothesisId,
            'incidentId': incidentId,
            'title': hypothesis['title'],
            'description': hypothesis['description'],
          }, conflictAlgorithm: ConflictAlgorithm.replace);

          if (hypothesis['fixes'] != null) {
            for (var fix in hypothesis['fixes']) {
              await db.insert('fixes', {
                'id': fix['id'],
                'hypothesisId': hypothesisId,
                'description': fix['description'],
                'stabilizes': fix['stabilizes'],
                'isOptimal': fix['isOptimal'],
                'consequenceDescription': fix['consequenceDescription'],
              }, conflictAlgorithm: ConflictAlgorithm.replace);
            }
          }
        }
      }
    }
    
    // Seed Initial User (if not exists)
    final List<Map<String, dynamic>> users = await db.query('users', limit: 1);
    if (users.isEmpty) {
      await db.insert('users', {
        'id': 'user_1',
        'name': 'Junior Investigator',
        'level': 1,
        'xp': 0,
        'streak': 0,
        'dailyChallengeStreak': 0,
        'lastDailySolvedAt': null,
        'logsViewed': 0,
        'incidentsSolved': 0,
        'perfectSolutions': 0,
      });
    }
  }
}
