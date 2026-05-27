import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/database_provider.dart';
import '../data/repositories/log_repository.dart';
import '../data/models/log_entry.dart';
import '../presentation/widgets/terminal_theme.dart';
import '../../incidents/providers/chaos_monkey_provider.dart';

final logRepositoryProvider = Provider<LogRepository>((ref) {
  return LogRepository(dbProvider: DatabaseProvider.instance);
});

final logFiltersProvider = StateProvider<LogFilterOptions>((ref) {
  return LogFilterOptions();
});

final terminalThemeProvider = StateProvider<TerminalTheme>((ref) {
  return TerminalTheme.matrix;
});

final logsProvider = FutureProvider.family<List<LogEntry>, String>((ref, incidentId) async {
  final filters = ref.watch(logFiltersProvider);
  final repository = ref.watch(logRepositoryProvider);
  final chaosImpact = ref.watch(activeChaosImpactProvider);
  
  final logs = await repository.getLogs(incidentId, filters: filters);

  if (chaosImpact == ChaosImpact.noisyLogs && (filters.regexSearch?.isEmpty ?? true) && filters.level == null) {
    // Inject noise if we are looking at unfiltered logs
    final noise = [
      LogEntry(
        id: 'noise_1',
        incidentId: incidentId,
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        level: 'DEBUG',
        service: 'background-worker',
        message: 'Heartbeat signal sent to master node.',
      ),
      LogEntry(
        id: 'noise_2',
        incidentId: incidentId,
        timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
        level: 'INFO',
        service: 'metrics-agent',
        message: 'Flushed 42 datapoints to prometheus.',
      ),
      LogEntry(
        id: 'noise_3',
        incidentId: incidentId,
        timestamp: DateTime.now().subtract(const Duration(minutes: 3)),
        level: 'DEBUG',
        service: 'auth-service',
        message: 'Cache hit for user session token.',
      ),
    ];
    return [...logs, ...noise]..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }
  
  return logs;
});
