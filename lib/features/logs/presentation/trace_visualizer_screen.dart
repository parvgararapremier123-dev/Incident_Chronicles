import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../shared/theme/app_theme.dart';
import '../providers/log_providers.dart';
import '../data/repositories/log_repository.dart';
import '../data/models/log_entry.dart';

class TraceVisualizerScreen extends ConsumerWidget {
  final String incidentId;
  final String correlationId;

  const TraceVisualizerScreen({
    super.key,
    required this.incidentId,
    required this.correlationId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // We can't easily use the logsProvider here because it uses logFiltersProvider
    // Better to fetch directly from repo or use a specific family provider
    final logsAsync = ref.watch(traceLogsProvider(TraceParams(incidentId, correlationId)));

    return Scaffold(
      appBar: AppBar(
        title: Text('TRACE: $correlationId'),
        backgroundColor: Colors.black,
      ),
      body: logsAsync.when(
        data: (logs) {
          if (logs.isEmpty) {
            return const Center(child: Text('No logs found for this trace ID'));
          }

          // Extract unique services in chronological order
          final services = <String>[];
          for (final log in logs) {
            if (services.isEmpty || services.last != log.service) {
              services.add(log.service);
            }
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              children: [
                const Text(
                  'DISTRIBUTED REQUEST FLOW',
                  style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                ),
                const SizedBox(height: 48),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: services.length,
                  separatorBuilder: (context, index) => _buildArrow(),
                  itemBuilder: (context, index) {
                    final serviceName = services[index];
                    final serviceLogs = logs.where((l) => l.service == serviceName).toList();
                    final hasError = serviceLogs.any((l) => l.level == 'ERROR');

                    return _buildServiceNode(serviceName, serviceLogs.length, hasError, index);
                  },
                ),
                const SizedBox(height: 48),
                _buildTraceDetails(logs),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildServiceNode(String name, int logCount, bool hasError, int index) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasError ? AppTheme.error.withValues(alpha: 0.5) : AppTheme.primary.withValues(alpha: 0.3),
          width: 2,
        ),
        boxShadow: [
          if (hasError)
            BoxShadow(color: AppTheme.error.withValues(alpha: 0.1), blurRadius: 10, spreadRadius: 2),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (hasError ? AppTheme.error : AppTheme.primary).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasError ? Icons.error_outline : Icons.dns_outlined,
              color: hasError ? AppTheme.error : AppTheme.primary,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.toUpperCase(),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.1),
                ),
                const SizedBox(height: 4),
                Text(
                  '$logCount events captured in this hop',
                  style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          if (hasError)
            const Text(
              'FAILURE',
              style: TextStyle(color: AppTheme.error, fontWeight: FontWeight.bold, fontSize: 10),
            ).animate(onPlay: (c) => c.repeat()).fadeIn().fadeOut(),
        ],
      ),
    ).animate().fadeIn(delay: (index * 200).ms).slideX(begin: -0.1, end: 0);
  }

  Widget _buildArrow() {
    return Container(
      height: 40,
      child: const Center(
        child: Icon(Icons.arrow_downward, color: AppTheme.border, size: 24),
      ),
    ).animate().fadeIn();
  }

  Widget _buildTraceDetails(List<LogEntry> logs) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('TRACE TIMELINE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 16),
          ...logs.map((l) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              children: [
                Text(
                  '${l.timestamp.millisecond}ms',
                  style: const TextStyle(color: AppTheme.textMuted, fontSize: 10, fontFamily: 'monospace'),
                ),
                const SizedBox(width: 12),
                Text(
                  '[${l.service}]',
                  style: const TextStyle(color: AppTheme.primary, fontSize: 10, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.message,
                    style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    ).animate().fadeIn(delay: 800.ms);
  }
}

class TraceParams {
  final String incidentId;
  final String correlationId;
  TraceParams(this.incidentId, this.correlationId);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TraceParams &&
          runtimeType == other.runtimeType &&
          incidentId == other.incidentId &&
          correlationId == other.correlationId;

  @override
  int get hashCode => incidentId.hashCode ^ correlationId.hashCode;
}

final traceLogsProvider = FutureProvider.family<List<LogEntry>, TraceParams>((ref, params) async {
  final repo = ref.watch(logRepositoryProvider);
  return repo.getLogs(params.incidentId, filters: LogFilterOptions(correlationId: params.correlationId));
});
