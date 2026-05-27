class Note {
  final String id;
  final String userId;
  final String incidentId;
  final String content;
  final DateTime updatedAt;

  Note({
    required this.id,
    required this.userId,
    required this.incidentId,
    required this.content,
    required this.updatedAt,
  });

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      userId: map['userId'],
      incidentId: map['incidentId'],
      content: map['content'],
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'incidentId': incidentId,
      'content': content,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
