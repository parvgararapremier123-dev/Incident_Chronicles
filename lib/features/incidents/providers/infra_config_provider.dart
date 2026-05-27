import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../seasons/data/models/incident.dart';

class InfraConfigState {
  final Map<String, double> values;
  InfraConfigState({required this.values});

  InfraConfigState copyWith({Map<String, double>? values}) {
    return InfraConfigState(values: values ?? this.values);
  }
}

class InfraConfigNotifier extends StateNotifier<InfraConfigState> {
  InfraConfigNotifier() : super(InfraConfigState(values: {}));

  void initialize(List<InfraConfig> configs) {
    if (state.values.isNotEmpty) return; // Already initialized
    final initialValues = <String, double>{};
    for (var config in configs) {
      initialValues[config.id] = config.currentValue;
    }
    state = InfraConfigState(values: initialValues);
  }

  void updateValue(String id, double value) {
    final newValues = Map<String, double>.from(state.values);
    newValues[id] = value;
    state = state.copyWith(values: newValues);
  }

  void reset(List<InfraConfig> configs) {
    final initialValues = <String, double>{};
    for (var config in configs) {
      initialValues[config.id] = config.currentValue;
    }
    state = InfraConfigState(values: initialValues);
  }
}

final infraConfigProvider = StateNotifierProvider<InfraConfigNotifier, InfraConfigState>((ref) {
  return InfraConfigNotifier();
});
