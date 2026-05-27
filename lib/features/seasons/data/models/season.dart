import 'incident.dart';

class Season {
  final String id;
  final String title;
  final String description;
  final String difficulty;
  final String? themeColor;
  final bool isLocked;
  final List<Incident> incidents;

  Season({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    this.themeColor,
    required this.isLocked,
    this.incidents = const [],
  });

  factory Season.fromJson(Map<String, dynamic> json, {List<Incident> incidents = const []}) {
    return Season(
      id: (json['id'] ?? 'unknown').toString(),
      title: (json['title'] ?? 'Untitled Season').toString(),
      description: (json['description'] ?? '').toString(),
      difficulty: (json['difficulty'] ?? 'Beginner').toString(),
      themeColor: json['themeColor']?.toString(),
      isLocked: (json['isLocked'] as int? ?? 1) == 1,
      incidents: incidents,
    );
  }

  Season copyWith({
    String? id,
    String? title,
    String? description,
    String? difficulty,
    String? themeColor,
    bool? isLocked,
    List<Incident>? incidents,
  }) {
    return Season(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      difficulty: difficulty ?? this.difficulty,
      themeColor: themeColor ?? this.themeColor,
      isLocked: isLocked ?? this.isLocked,
      incidents: incidents ?? this.incidents,
    );
  }
}
