import '../../../../core/database/database_provider.dart';

class IncidentModel {
  final String id;
  final String title;
  final String description;
  final String severity;
  final String seasonId;
  final int sequenceOrder;
  final String status;
  final String? correctHypothesisId;
  final String? correctFixId;

  IncidentModel({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.seasonId,
    required this.sequenceOrder,
    required this.status,
    this.correctHypothesisId,
    this.correctFixId,
  });

  factory IncidentModel.fromMap(Map<String, dynamic> map) {
    return IncidentModel(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      severity: map['severity'],
      seasonId: map['seasonId'],
      sequenceOrder: map['sequenceOrder'] ?? 0,
      status: map['status'],
      correctHypothesisId: map['correctHypothesisId'],
      correctFixId: map['correctFixId'],
    );
  }
}

class IncidentMetric {
  final String phase;
  final int latencyMs;
  final double errorRate;

  IncidentMetric({
    required this.phase,
    required this.latencyMs,
    required this.errorRate,
  });

  factory IncidentMetric.fromMap(Map<String, dynamic> map) {
    return IncidentMetric(
      phase: map['phase'],
      latencyMs: map['latencyMs'],
      errorRate: map['errorRate']?.toDouble() ?? 0.0,
    );
  }
}

class IncidentRepository {
  final DatabaseProvider _dbProvider;

  IncidentRepository({DatabaseProvider? dbProvider})
      : _dbProvider = dbProvider ?? DatabaseProvider.instance;

  Future<List<IncidentModel>> getIncidentsBySeason(String seasonId) async {
    final db = await _dbProvider.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'incidents',
      where: 'seasonId = ?',
      whereArgs: [seasonId],
      orderBy: 'sequenceOrder ASC',
    );

    return List.generate(maps.length, (i) {
      return IncidentModel.fromMap(maps[i]);
    });
  }

  Future<IncidentModel?> getIncidentById(String id) async {
    final db = await _dbProvider.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'incidents',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return IncidentModel.fromMap(maps.first);
    }
    return null;
  }

  Future<List<IncidentMetric>> getIncidentMetrics(String incidentId) async {
    final db = await _dbProvider.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'incident_metrics',
      where: 'incidentId = ?',
      whereArgs: [incidentId],
    );

    return List.generate(maps.length, (i) {
      return IncidentMetric.fromMap(maps[i]);
    });
  }
}

