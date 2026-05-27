import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/hypothesis.dart';
import '../data/repositories/hypothesis_repository.dart';
import '../../../core/database/database_provider.dart';

final hypothesisRepositoryProvider = Provider<HypothesisRepository>((ref) {
  return HypothesisRepository(databaseProvider: DatabaseProvider.instance);
});

final hypothesesProvider = FutureProvider.family<List<Hypothesis>, String>((ref, incidentId) async {
  final repository = ref.watch(hypothesisRepositoryProvider);
  return repository.getHypothesesForIncident(incidentId);
});
