import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/glass.dart';
import '../providers/season_providers.dart';
import '../providers/daily_challenge_provider.dart';
import '../../profile/providers/profile_providers.dart';
import '../../incidents/providers/timer_provider.dart';
import 'widgets/incident_node.dart';

class SeasonSelectorScreen extends ConsumerWidget {
  const SeasonSelectorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seasonsAsyncValue = ref.watch(seasonsProvider);
    final tagsAsyncValue = ref.watch(tagsProvider);
    final selectedTags = ref.watch(selectedTagsProvider);
    final dailyChallengeAsync = ref.watch(dailyChallengeProvider);

    return seasonsAsyncValue.when(
      data: (seasons) {
        if (seasons.isEmpty) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            appBar: glassAppBar(
              title: 'INCIDENT CHRONICLES',
              actions: [
                IconButton(
                  icon: const Icon(Icons.person_outline),
                  onPressed: () => context.push('/profile'),
                ),
              ],
            ),
            body: const Center(
              child: Text('No seasons available.'),
            ),
          );
        }

        return DefaultTabController(
          length: seasons.length,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: glassAppBar(
              title: 'INCIDENT CHRONICLES',
              actions: [
                IconButton(
                  icon: const Icon(Icons.person_outline),
                  onPressed: () => context.push('/profile'),
                ),
              ],
              bottom: TabBar(
                isScrollable: true,
                tabs: seasons.map((season) => Tab(text: season.title)).toList(),
                indicatorColor: AppTheme.primary,
                labelColor: AppTheme.primary,
                unselectedLabelColor: AppTheme.textMuted,
              ),
            ),
            body: Column(
              children: [
                tagsAsyncValue.when(
                  data: (tags) {
                    if (tags.isEmpty) return const SizedBox.shrink();
                    return SizedBox(
                      height: 50,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: tags.length,
                        itemBuilder: (context, index) {
                          final tag = tags[index];
                          final isSelected = selectedTags.contains(tag.id);
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: FilterChip(
                              label: Text(tag.name, style: const TextStyle(fontSize: 12)),
                              selected: isSelected,
                              onSelected: (selected) {
                                final notifier = ref.read(selectedTagsProvider.notifier);
                                if (selected) {
                                  notifier.state = {...selectedTags, tag.id};
                                } else {
                                  notifier.state = selectedTags.where((id) => id != tag.id).toSet();
                                }
                              },
                              backgroundColor: AppTheme.surfaceLight,
                              selectedColor: AppTheme.primary.withValues(alpha: 0.2),
                              checkmarkColor: AppTheme.primary,
                            ),
                          );
                        },
                      ),
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                Expanded(
                  child: TabBarView(
                    children: seasons.map((season) {
                      final filteredIncidents = selectedTags.isEmpty
                          ? season.incidents
                          : season.incidents.where((incident) =>
                              incident.tags.any((tag) => selectedTags.contains(tag.id))
                            ).toList();

                      if (filteredIncidents.isEmpty) {
                        return const Center(child: Text('No incidents match the selected filters.'));
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                        itemCount: filteredIncidents.length,
                        itemBuilder: (context, index) {
                          final incident = filteredIncidents[index];
                          
                          // Locking logic: locked if season is locked OR previous incident in season is not resolved
                          final incidentIdxInSeason = season.incidents.indexOf(incident);
                          final isFirstInSeason = incidentIdxInSeason == 0;
                          final previousResolved = isFirstInSeason || season.incidents[incidentIdxInSeason - 1].status == 'resolved';
                          final isIncidentLocked = season.isLocked || !previousResolved;

                          return IncidentNode(
                            incident: incident,
                            isLocked: isIncidentLocked,
                            isLast: index == filteredIncidents.length - 1,
                            onTap: () {
                              if (isIncidentLocked) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Resolve previous incidents to unlock this one.')),
                                );
                                return;
                              }
                              ref.read(timerProvider.notifier).reset();
                              ref.read(timerProvider.notifier).start();
                              context.push('/incident/${incident.id}/role');
                            },
                          ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.1, end: 0);
                        },
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
            floatingActionButton: dailyChallengeAsync.when(
              data: (challenge) {
                final userStatsAsync = ref.watch(userStatsProvider('user_1'));
                final streak = userStatsAsync.maybeWhen(
                  data: (stats) => stats['dailyChallengeStreak'] ?? 0,
                  orElse: () => 0,
                );

                return FloatingActionButton.extended(
                  onPressed: () {
                    if (challenge.incident != null) {
                      ref.read(timerProvider.notifier).reset();
                      ref.read(timerProvider.notifier).start();
                      context.push('/incident/${challenge.incident!.id}/role');
                    }
                  },
                  icon: Badge(
                    label: streak > 0 ? Text('$streak') : null,
                    isLabelVisible: streak > 0,
                    child: const Icon(Icons.calendar_today),
                  ),
                  label: Text(challenge.title),
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Scaffold(
        body: Center(
          child: Text('Error: $error', style: const TextStyle(color: Colors.red)),
        ),
      ),
    );
  }
}

