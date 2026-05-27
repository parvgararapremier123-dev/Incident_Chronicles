import 'package:fl_chart/fl_chart.dart';
import '../../../../core/database/database_provider.dart';
import '../models/log_entry.dart';

class LogFilterOptions {
  final String? level;
  final String? service;
  final String? correlationId;
  final String? regexSearch;
  final DateTime? startTime;
  final DateTime? endTime;

  LogFilterOptions({
    this.level,
    this.service,
    this.correlationId,
    this.regexSearch,
    this.startTime,
    this.endTime,
  });

  LogFilterOptions copyWith({
    String? level,
    String? service,
    String? correlationId,
    String? regexSearch,
    DateTime? startTime,
    DateTime? endTime,
  }) {
    return LogFilterOptions(
      level: level ?? this.level,
      service: service ?? this.service,
      correlationId: correlationId ?? this.correlationId,
      regexSearch: regexSearch ?? this.regexSearch,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }
}

class LogRepository {
  final DatabaseProvider _dbProvider;

  LogRepository({DatabaseProvider? dbProvider})
      : _dbProvider = dbProvider ?? DatabaseProvider.instance;

  Future<List<LogEntry>> getLogs(String incidentId, {LogFilterOptions? filters}) async {
    final db = await _dbProvider.database;
    
    String whereClause = 'incidentId = ?';
    List<dynamic> whereArgs = [incidentId];

    if (filters != null) {
      if (filters.level != null && filters.level!.isNotEmpty) {
        whereClause += ' AND level = ?';
        whereArgs.add(filters.level);
      }
      if (filters.service != null && filters.service!.isNotEmpty) {
        whereClause += ' AND service = ?';
        whereArgs.add(filters.service);
      }
      if (filters.correlationId != null && filters.correlationId!.isNotEmpty) {
        whereClause += ' AND correlationId = ?';
        whereArgs.add(filters.correlationId);
      }
      if (filters.startTime != null) {
        whereClause += ' AND timestamp >= ?';
        whereArgs.add(filters.startTime!.toIso8601String());
      }
      if (filters.endTime != null) {
        whereClause += ' AND timestamp <= ?';
        whereArgs.add(filters.endTime!.toIso8601String());
      }
      // Note: SQLite LIKE is not true regex, but we can do basic search here.
      // For true regex, we'd need to filter in memory after fetching.
      if (filters.regexSearch != null && filters.regexSearch!.isNotEmpty) {
        whereClause += ' AND message LIKE ?';
        whereArgs.add('%${filters.regexSearch}%');
      }
    }

    final List<Map<String, dynamic>> maps = await db.query(
      'log_entries',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'timestamp ASC',
    );

    return List.generate(maps.length, (i) {
      return LogEntry.fromMap(maps[i]);
    });
  }

  Future<List<LogEntry>> getPinnedLogs(String incidentId) async {
    final db = await _dbProvider.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'log_entries',
      where: 'incidentId = ? AND pinned = 1',
      whereArgs: [incidentId],
      orderBy: 'timestamp ASC',
    );

    return List.generate(maps.length, (i) {
      return LogEntry.fromMap(maps[i]);
    });
  }

  Future<void> togglePin(String logId, bool isPinned) async {
    final db = await _dbProvider.database;
    await db.update(
      'log_entries',
      {'pinned': isPinned ? 1 : 0},
      where: 'id = ?',
      whereArgs: [logId],
    );
  }

  Future<Map<String, List<FlSpot>>> getIncidentMetrics(String incidentId) async {
    final logs = await getLogs(incidentId);
    if (logs.isEmpty) return {'errorRates': [], 'latencies': []};

    final startTime = logs.first.timestamp;
    
    // Bucket by 30-second intervals for more granularity
    const interval = Duration(seconds: 30);
    
    final Map<int, int> totalCounts = {};
    final Map<int, int> errorCounts = {};
    final Map<int, List<int>> latencies = {};
    
    final latencyRegex = RegExp(r'(?:Duration|Time):\s*(\d+)ms');

    for (final log in logs) {
      final diff = log.timestamp.difference(startTime).inSeconds;
      final bucket = diff ~/ interval.inSeconds;
      
      totalCounts[bucket] = (totalCounts[bucket] ?? 0) + 1;
      if (log.level == 'ERROR') {
        errorCounts[bucket] = (errorCounts[bucket] ?? 0) + 1;
      }
      
      final match = latencyRegex.firstMatch(log.message);
      if (match != null) {
        final latency = int.parse(match.group(1)!);
        latencies.putIfAbsent(bucket, () => []).add(latency);
      }
    }
    
    final List<FlSpot> errorRateSpots = [];
    final List<FlSpot> latencySpots = [];
    
    final sortedBuckets = totalCounts.keys.toList()..sort();
    for (final bucket in sortedBuckets) {
      final x = bucket.toDouble();
      
      final total = totalCounts[bucket]!;
      final errors = errorCounts[bucket] ?? 0;
      errorRateSpots.add(FlSpot(x, (errors / total) * 100));
      
      if (latencies.containsKey(bucket)) {
        final bucketLatencies = latencies[bucket]!;
        final avgLatency = bucketLatencies.reduce((a, b) => a + b) / bucketLatencies.length;
        latencySpots.add(FlSpot(x, avgLatency));
      }
    }
    
    return {
      'errorRates': errorRateSpots,
      'latencies': latencySpots,
    };
  }
}
