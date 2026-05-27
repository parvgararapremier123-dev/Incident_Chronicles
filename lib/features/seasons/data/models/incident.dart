import 'tag.dart';

class InfraConfig {
  final String id;
  final String name;
  final double currentValue;
  final double min;
  final double max;
  final double optimalMin;
  final double optimalMax;

  InfraConfig({
    required this.id,
    required this.name,
    required this.currentValue,
    required this.min,
    required this.max,
    required this.optimalMin,
    required this.optimalMax,
  });

  factory InfraConfig.fromJson(Map<String, dynamic> json) {
    return InfraConfig(
      id: json['id'],
      name: json['name'],
      currentValue: (json['currentValue'] as num).toDouble(),
      min: (json['min'] as num).toDouble(),
      max: (json['max'] as num).toDouble(),
      optimalMin: (json['optimalMin'] as num).toDouble(),
      optimalMax: (json['optimalMax'] as num).toDouble(),
    );
  }

  InfraConfig copyWith({double? currentValue}) {
    return InfraConfig(
      id: id,
      name: name,
      currentValue: currentValue ?? this.currentValue,
      min: min,
      max: max,
      optimalMin: optimalMin,
      optimalMax: optimalMax,
    );
  }

  bool get isOptimal => currentValue >= optimalMin && currentValue <= optimalMax;
}

class Incident {
  final String id;
  final String title;
  final String description;
  final String severity;
  final String seasonId;
  final String? skillCategory;
  final int baseDifficulty;
  final int sequenceOrder;
  final int? averageTimeSeconds;
  final int? timeThreshold;
  final bool isBoss;
  final String status;
  final String? correctHypothesisId;
  final String? correctFixId;
  final List<Tag> tags;
  final List<String> affectedServices;
  final List<String> criticalLogIds;
  final List<InfraConfig> configs;

  Incident({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.seasonId,
    this.skillCategory,
    this.baseDifficulty = 1,
    this.sequenceOrder = 0,
    this.averageTimeSeconds,
    this.timeThreshold,
    this.isBoss = false,
    required this.status,
    this.correctHypothesisId,
    this.correctFixId,
    this.tags = const [],
    this.affectedServices = const [],
    this.criticalLogIds = const [],
    this.configs = const [],
  });

  factory Incident.fromJson(Map<String, dynamic> json, {List<Tag> tags = const []}) {
    return Incident(
      id: (json['id'] ?? 'unknown').toString(),
      title: (json['title'] ?? 'Untitled Incident').toString(),
      description: (json['description'] ?? '').toString(),
      severity: (json['severity'] ?? 'LOW').toString(),
      seasonId: (json['seasonId'] ?? 'unknown').toString(),
      skillCategory: json['skillCategory']?.toString(),
      baseDifficulty: json['baseDifficulty'] != null ? int.parse(json['baseDifficulty'].toString()) : 1,
      sequenceOrder: json['sequenceOrder'] != null ? int.parse(json['sequenceOrder'].toString()) : 0,
      averageTimeSeconds: json['averageTimeSeconds'] != null ? int.parse(json['averageTimeSeconds'].toString()) : null,
      timeThreshold: json['timeThreshold'] != null ? int.parse(json['timeThreshold'].toString()) : null,
      isBoss: json['isBoss'] == 1,
      status: (json['status'] ?? 'open').toString(),
      correctHypothesisId: json['correctHypothesisId']?.toString(),
      correctFixId: json['correctFixId']?.toString(),
      tags: tags,
      affectedServices: (json['affectedServices'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      criticalLogIds: (json['criticalLogIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      configs: (json['configs'] as List<dynamic>?)?.map((e) => InfraConfig.fromJson(e)).toList() ?? [],
    );
  }

  Incident copyWith({
    String? id,
    String? title,
    String? description,
    String? severity,
    String? seasonId,
    String? skillCategory,
    int? baseDifficulty,
    int? sequenceOrder,
    int? averageTimeSeconds,
    int? timeThreshold,
    bool? isBoss,
    String? status,
    String? correctHypothesisId,
    String? correctFixId,
    List<Tag>? tags,
    List<String>? affectedServices,
    List<String>? criticalLogIds,
    List<InfraConfig>? configs,
  }) {
    return Incident(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      severity: severity ?? this.severity,
      seasonId: seasonId ?? this.seasonId,
      skillCategory: skillCategory ?? this.skillCategory,
      baseDifficulty: baseDifficulty ?? this.baseDifficulty,
      sequenceOrder: sequenceOrder ?? this.sequenceOrder,
      averageTimeSeconds: averageTimeSeconds ?? this.averageTimeSeconds,
      timeThreshold: timeThreshold ?? this.timeThreshold,
      isBoss: isBoss ?? this.isBoss,
      status: status ?? this.status,
      correctHypothesisId: correctHypothesisId ?? this.correctHypothesisId,
      correctFixId: correctFixId ?? this.correctFixId,
      tags: tags ?? this.tags,
      affectedServices: affectedServices ?? this.affectedServices,
      criticalLogIds: criticalLogIds ?? this.criticalLogIds,
      configs: configs ?? this.configs,
    );
  }
}
