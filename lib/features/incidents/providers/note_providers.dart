import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/note_repository.dart';
import '../data/models/note.dart';

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return NoteRepository();
});

final noteProvider = FutureProvider.family<Note?, String>((ref, incidentId) async {
  final repository = ref.watch(noteRepositoryProvider);
  // Hardcoded userId for MVP
  return repository.getNoteForIncident('user_1', incidentId);
});

final pastFailedHypothesesProvider = FutureProvider.family<List<String>, String>((ref, incidentId) async {
  final repository = ref.watch(noteRepositoryProvider);
  // Hardcoded userId for MVP
  return repository.getPastFailedHypotheses('user_1', incidentId);
});
