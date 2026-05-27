import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/theme/app_theme.dart';
import '../domain/post_mortem_generator.dart';
import '../../logs/data/models/log_entry.dart';

class PostMortemScreen extends ConsumerWidget {
  final PostMortemReport report;

  const PostMortemScreen({super.key, required this.report});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('INCIDENT REPORT', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            tooltip: 'Copy Markdown',
            onPressed: () {
              Clipboard.setData(ClipboardData(text: report.toMarkdown()));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Report copied to clipboard!')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('INCIDENT POST-MORTEM'),
            Text('Generated: ${report.generatedAt.toLocal()}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 32),
            
            _buildSubsectionTitle('1. EXECUTIVE SUMMARY'),
            _buildTable([
              ['Incident', report.incidentTitle],
              ['Severity', report.severity],
              ['Role Assumed', report.role.displayName],
              ['Time to Detect (TTD)', report.formattedDetectionTime],
              ['Time to Resolve (TTR)', report.formattedTime],
              ['Evidence Accuracy', '${report.evidenceScore.toInt()}%'],
              ['Infra Optimality', '${report.infraOptimalityScore.toInt()}%'],
              ['Fix Optimality', report.isOptimal == true ? 'OPTIMAL' : 'SUB-OPTIMAL'],
            ]),
            const SizedBox(height: 32),

            if (report.fixConsequence != null) ...[
              _buildSubsectionTitle('2. RESOLUTION CONSEQUENCE'),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: report.isOptimal == true ? Colors.green[50] : Colors.orange[50],
                  border: Border.all(color: report.isOptimal == true ? Colors.green[200]! : Colors.orange[200]!),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  report.fixConsequence!,
                  style: const TextStyle(color: Colors.black87, height: 1.5, fontSize: 14),
                ),
              ),
              const SizedBox(height: 32),
            ],

            _buildSubsectionTitle('3. INVESTIGATOR ANALYSIS'),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                border: Border.all(color: Colors.grey[200]!),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                report.analysisNotes.isEmpty ? 'No analysis notes provided.' : report.analysisNotes,
                style: const TextStyle(color: Colors.black87, height: 1.5, fontSize: 14),
              ),
            ),
            const SizedBox(height: 32),

            _buildSubsectionTitle('4. KEY EVIDENCE (PINNED LOGS)'),
            if (report.evidenceLogs.isEmpty)
              const Text('No logs were pinned as evidence.', style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey))
            else
              ...report.evidenceLogs.map((log) => _buildLogEvidence(log)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildSubsectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54),
      ),
    );
  }

  Widget _buildTable(List<List<String>> rows) {
    return Table(
      border: TableBorder.all(color: Colors.grey[300]!),
      columnWidths: const {
        0: FixedColumnWidth(150),
      },
      children: rows.map((row) => TableRow(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Text(row[0], style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 13)),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Text(row[1], style: const TextStyle(color: Colors.black87, fontSize: 13)),
          ),
        ],
      )).toList(),
    );
  }

  Widget _buildLogEvidence(LogEntry log) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${log.service} @ ${log.timestamp}', style: const TextStyle(color: AppTheme.primary, fontSize: 11, fontFamily: 'monospace')),
          const SizedBox(height: 8),
          Text('[${log.level}] ${log.message}', style: const TextStyle(color: Colors.white, fontSize: 12, fontFamily: 'monospace')),
        ],
      ),
    );
  }
}
