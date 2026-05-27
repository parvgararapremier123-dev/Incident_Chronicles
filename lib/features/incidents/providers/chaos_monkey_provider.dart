import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'timer_provider.dart';

enum ChaosImpact {
  none,
  metricDelay,
  noisyLogs,
  uiJitter,
}

class ChaosEvent {
  final String id;
  final String title;
  final String message;
  final ChaosImpact impact;
  final int startedAtSeconds;
  final int durationSeconds;

  ChaosEvent({
    required this.id,
    required this.title,
    required this.message,
    required this.impact,
    required this.startedAtSeconds,
    this.durationSeconds = 30,
  });

  bool isActive(int currentSeconds) {
    return currentSeconds >= startedAtSeconds && currentSeconds < (startedAtSeconds + durationSeconds);
  }
}

class ChaosMonkeyState {
  final List<ChaosEvent> activeEvents;
  final List<ChaosEvent> history;

  ChaosMonkeyState({this.activeEvents = const [], this.history = const []});

  ChaosMonkeyState copyWith({List<ChaosEvent>? activeEvents, List<ChaosEvent>? history}) {
    return ChaosMonkeyState(
      activeEvents: activeEvents ?? this.activeEvents,
      history: history ?? this.history,
    );
  }
}

class ChaosMonkeyNotifier extends StateNotifier<ChaosMonkeyState> {
  final Random _random = Random();
  
  ChaosMonkeyNotifier() : super(ChaosMonkeyState());

  void checkAndTrigger(int elapsedSeconds) {
    // Clean up expired events
    final stillActive = state.activeEvents.where((e) => e.isActive(elapsedSeconds)).toList();
    if (stillActive.length != state.activeEvents.length) {
      state = state.copyWith(activeEvents: stillActive);
    }

    // Attempt to trigger new event every 20 seconds, with 30% probability
    if (elapsedSeconds > 0 && elapsedSeconds % 20 == 0 && _random.nextDouble() < 0.3) {
      _triggerRandomEvent(elapsedSeconds);
    }
  }

  void _triggerRandomEvent(int start) {
    final events = [
      ChaosEvent(
        id: 'chaos_${start}_1',
        title: 'Network Jitter',
        message: 'High network jitter detected in US-West cluster. Observation tools may be delayed.',
        impact: ChaosImpact.metricDelay,
        startedAtSeconds: start,
      ),
      ChaosEvent(
        id: 'chaos_${start}_2',
        title: 'Cache Flush',
        message: 'A background job accidentally flushed the global session cache. Expect noisy auth logs.',
        impact: ChaosImpact.noisyLogs,
        startedAtSeconds: start,
      ),
      ChaosEvent(
        id: 'chaos_${start}_3',
        title: 'Deploy Interference',
        message: 'An unrelated team just started a canary deploy in the same namespace. Watch for resource contention.',
        impact: ChaosImpact.uiJitter,
        startedAtSeconds: start,
      ),
    ];

    final newEvent = events[_random.nextInt(events.length)];
    
    // Don't trigger same impact twice simultaneously
    if (state.activeEvents.any((e) => e.impact == newEvent.impact)) return;

    state = state.copyWith(
      activeEvents: [...state.activeEvents, newEvent],
      history: [...state.history, newEvent],
    );
  }

  void reset() {
    state = ChaosMonkeyState();
  }
}

final chaosMonkeyProvider = StateNotifierProvider<ChaosMonkeyNotifier, ChaosMonkeyState>((ref) {
  final notifier = ChaosMonkeyNotifier();
  
  // Watch timer to trigger events
  ref.listen<TimerState>(timerProvider, (previous, next) {
    if (next.isRunning && next.elapsedSeconds != previous?.elapsedSeconds) {
      notifier.checkAndTrigger(next.elapsedSeconds);
    }
  });

  return notifier;
});

final activeChaosImpactProvider = Provider<ChaosImpact>((ref) {
  final activeEvents = ref.watch(chaosMonkeyProvider).activeEvents;
  if (activeEvents.isEmpty) return ChaosImpact.none;
  // For simplicity, return the impact of the latest event
  return activeEvents.last.impact;
});
