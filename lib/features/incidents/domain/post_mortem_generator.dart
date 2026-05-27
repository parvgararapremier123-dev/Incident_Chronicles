import '../../logs/data/models/log_entry.dart';
import '../../incidents/providers/role_provider.dart';

class PostMortemReport {
  final String incidentTitle;
  final String severity;
  final Role role;
  final int resolutionTimeSeconds;
  final int? detectionTimeSeconds;
  final double evidenceScore;
  final double infraOptimalityScore;
  final String analysisNotes;
  final List<LogEntry> evidenceLogs;
  final String? fixConsequence;
  final bool? isOptimal;
  final DateTime generatedAt;

  PostMortemReport({
    required this.incidentTitle,
    required this.severity,
    required this.role,
    required this.resolutionTimeSeconds,
    this.detectionTimeSeconds,
    this.evidenceScore = 0,
    this.infraOptimalityScore = 0,
    required this.analysisNotes,
    required this.evidenceLogs,
    this.fixConsequence,
    this.isOptimal,
    required this.generatedAt,
  });

  String get formattedTime => _formatDuration(resolutionTimeSeconds);
  String get formattedDetectionTime => detectionTimeSeconds != null ? _formatDuration(detectionTimeSeconds!) : 'N/A';

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds / 60).floor();
    final seconds = totalSeconds % 60;
    return '${minutes}m ${seconds}s';
  }

  String toMarkdown() {
    final buffer = StringBuffer();
    buffer.writeln('# INCIDENT POST-MORTEM');
    buffer.writeln('Generated: ${generatedAt.toLocal()}');
    buffer.writeln();
    buffer.writeln('## 1. EXECUTIVE SUMMARY');
    buffer.writeln('| Field | Value |');
    buffer.writeln('| :--- | :--- |');
    buffer.writeln('| **Incident** | $incidentTitle |');
    buffer.writeln('| **Severity** | $severity |');
    buffer.writeln('| **Role Assumed** | ${role.displayName} |');
    buffer.writeln('| **Time to Detect (TTD)** | $formattedDetectionTime |');
    buffer.writeln('| **Time to Resolve (TTR)** | $formattedTime |');
    buffer.writeln('| **Evidence Pinned** | ${evidenceScore.toInt()}% accuracy |');
    buffer.writeln('| **Infra Tuning** | ${infraOptimalityScore.toInt()}% optimality |');
    buffer.writeln('| **Fix Optimality** | ${isOptimal == true ? "OPTIMAL" : "SUB-OPTIMAL"} |');
    buffer.writeln();
    if (fixConsequence != null) {
      buffer.writeln('## 2. RESOLUTION CONSEQUENCE');
      buffer.writeln(fixConsequence!);
      buffer.writeln();
    }
    buffer.writeln('## 3. INVESTIGATOR ANALYSIS');
    buffer.writeln(analysisNotes.isEmpty ? '_No analysis notes provided._' : analysisNotes);
    buffer.writeln();
    buffer.writeln('## 4. KEY EVIDENCE (PINNED LOGS)');
    if (evidenceLogs.isEmpty) {
      buffer.writeln('_No logs were pinned as evidence during this investigation._');
    } else {
      for (var log in evidenceLogs) {
        buffer.writeln('### ${log.service} @ ${log.timestamp}');
        buffer.writeln('```');
        buffer.writeln('[${log.level}] ${log.message}');
        buffer.writeln('```');
      }
    }
    return buffer.toString();
  }
}
