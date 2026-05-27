class LogEntry {
  final String id;
  final String incidentId;
  final DateTime timestamp;
  final String level;
  final String service;
  final String message;
  final String? correlationId;
  final bool isPinned;

  const LogEntry({
    required this.id,
    required this.incidentId,
    required this.timestamp,
    required this.level,
    required this.service,
    required this.message,
    this.correlationId,
    this.isPinned = false,
  });

  factory LogEntry.fromMap(Map<String, dynamic> map) {
    return LogEntry(
      id: (map['id'] ?? 'unknown').toString(),
      incidentId: (map['incidentId'] ?? 'unknown').toString(),
      timestamp: DateTime.tryParse(map['timestamp']?.toString() ?? '') ?? DateTime.now(),
      level: (map['level'] ?? 'INFO').toString(),
      service: (map['service'] ?? 'unknown').toString(),
      message: (map['message'] ?? '').toString(),
      correlationId: map['correlationId']?.toString(),
      isPinned: map['pinned'] == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'incidentId': incidentId,
      'timestamp': timestamp.toIso8601String(),
      'level': level,
      'service': service,
      'message': message,
      'correlationId': correlationId,
      'pinned': isPinned ? 1 : 0,
    };
  }

  LogEntry copyWith({
    String? id,
    String? incidentId,
    DateTime? timestamp,
    String? level,
    String? service,
    String? message,
    String? correlationId,
    bool? isPinned,
  }) {
    return LogEntry(
      id: id ?? this.id,
      incidentId: incidentId ?? this.incidentId,
      timestamp: timestamp ?? this.timestamp,
      level: level ?? this.level,
      service: service ?? this.service,
      message: message ?? this.message,
      correlationId: correlationId ?? this.correlationId,
      isPinned: isPinned ?? this.isPinned,
    );
  }
}
