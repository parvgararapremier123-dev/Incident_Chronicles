import 'fix.dart';

class Hypothesis {
  final String id;
  final String incidentId;
  final String title;
  final String description;
  final List<Fix> fixes;

  Hypothesis({
    required this.id,
    required this.incidentId,
    required this.title,
    required this.description,
    this.fixes = const [],
  });

  factory Hypothesis.fromMap(Map<String, dynamic> map, {List<Fix>? fixes}) {
    return Hypothesis(
      id: map['id'] as String,
      incidentId: map['incidentId'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      fixes: fixes ?? [],
    );
  }

  Hypothesis copyWith({
    String? id,
    String? incidentId,
    String? title,
    String? description,
    List<Fix>? fixes,
  }) {
    return Hypothesis(
      id: id ?? this.id,
      incidentId: incidentId ?? this.incidentId,
      title: title ?? this.title,
      description: description ?? this.description,
      fixes: fixes ?? this.fixes,
    );
  }
}
