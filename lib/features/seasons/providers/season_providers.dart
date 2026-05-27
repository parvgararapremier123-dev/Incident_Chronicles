import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_provider.dart';
import '../data/models/season.dart';
import '../data/models/tag.dart';
import '../data/repositories/season_repository.dart';

final seasonRepositoryProvider = FutureProvider<SeasonRepository>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  return SeasonRepository(db);
});

final seasonsProvider = FutureProvider<List<Season>>((ref) async {
  final repository = await ref.watch(seasonRepositoryProvider.future);
  return repository.getSeasonsWithIncidents();
});

final tagsProvider = FutureProvider<List<Tag>>((ref) async {
  final repository = await ref.watch(seasonRepositoryProvider.future);
  return repository.getAllTags();
});

final selectedTagsProvider = StateProvider<Set<String>>((ref) => {});
