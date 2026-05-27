import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/user_repository.dart';
import '../data/models/user_profile.dart';
import '../data/models/badge.dart';
import '../data/models/user_mastery.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});

final userProfileProvider = FutureProvider.family<UserProfile?, String>((ref, userId) async {
  final repository = ref.watch(userRepositoryProvider);
  return repository.getUser(userId);
});

final userBadgesProvider = FutureProvider.family<List<Badge>, String>((ref, userId) async {
  final repository = ref.watch(userRepositoryProvider);
  return repository.getBadgesWithStatus(userId);
});

final userStatsProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, userId) async {
  final repository = ref.watch(userRepositoryProvider);
  return repository.getUserStats(userId);
});

final userMasteryProvider = FutureProvider.family<List<UserMastery>, String>((ref, userId) async {
  final repository = ref.watch(userRepositoryProvider);
  return repository.getUserMastery(userId);
});
