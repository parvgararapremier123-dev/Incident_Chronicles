class Fix {
  final String id;
  final String hypothesisId;
  final String description;
  final bool stabilizes;
  final bool isOptimal;
  final String? consequenceDescription;

  Fix({
    required this.id,
    required this.hypothesisId,
    required this.description,
    this.stabilizes = true,
    this.isOptimal = true,
    this.consequenceDescription,
  });

  factory Fix.fromMap(Map<String, dynamic> map) {
    return Fix(
      id: map['id'] as String,
      hypothesisId: map['hypothesisId'] as String,
      description: map['description'] as String,
      stabilizes: (map['stabilizes'] as int? ?? 1) == 1,
      isOptimal: (map['isOptimal'] as int? ?? 1) == 1,
      consequenceDescription: map['consequenceDescription'] as String?,
    );
  }
}
