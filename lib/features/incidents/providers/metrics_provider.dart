import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/incident_repository.dart';

final incidentRepositoryProvider = Provider<IncidentRepository>((ref) {
  return IncidentRepository();
});

final incidentMetricsProvider = FutureProvider.family<List<IncidentMetric>, String>((ref, incidentId) async {
  final repository = ref.watch(incidentRepositoryProvider);
  return repository.getIncidentMetrics(incidentId);
});
