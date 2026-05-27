import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'chaos_monkey_provider.dart';

class TimerState {
  final int elapsedSeconds;
  final bool isRunning;
  final int? detectionTimeSeconds;

  TimerState({this.elapsedSeconds = 0, this.isRunning = false, this.detectionTimeSeconds});

  String get formattedTime {
    final minutes = (elapsedSeconds / 60).floor().toString().padLeft(2, '0');
    final seconds = (elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  TimerState copyWith({int? elapsedSeconds, bool? isRunning, int? detectionTimeSeconds}) {
    return TimerState(
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      isRunning: isRunning ?? this.isRunning,
      detectionTimeSeconds: detectionTimeSeconds ?? this.detectionTimeSeconds,
    );
  }
}

class TimerNotifier extends StateNotifier<TimerState> {
  final Ref ref;
  Timer? _timer;

  TimerNotifier(this.ref) : super(TimerState());

  void start() {
    if (state.isRunning) return;
    state = state.copyWith(isRunning: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      state = state.copyWith(elapsedSeconds: state.elapsedSeconds + 1);
    });
  }

  void stop() {
    _timer?.cancel();
    state = state.copyWith(isRunning: false);
  }

  void reset() {
    _timer?.cancel();
    state = TimerState();
    ref.read(chaosMonkeyProvider.notifier).reset();
  }

  void recordDetection() {
    if (state.detectionTimeSeconds == null) {
      state = state.copyWith(detectionTimeSeconds: state.elapsedSeconds);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final timerProvider = StateNotifierProvider<TimerNotifier, TimerState>((ref) {
  return TimerNotifier(ref);
});
