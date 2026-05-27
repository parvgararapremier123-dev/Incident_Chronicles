import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../../seasons/data/models/incident.dart';
import '../../providers/infra_config_provider.dart';

class InfraConfigPanel extends ConsumerWidget {
  final List<InfraConfig> configs;

  const InfraConfigPanel({super.key, required this.configs});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (configs.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Text('No configurable variables for this incident.', style: TextStyle(color: AppTheme.textMuted)),
        ),
      );
    }

    final configState = ref.watch(infraConfigProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'INFRASTRUCTURE TUNING',
              style: TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.0),
            ),
            IconButton(
              icon: const Icon(Icons.restart_alt, size: 18, color: AppTheme.textMuted),
              onPressed: () => ref.read(infraConfigProvider.notifier).reset(configs),
              tooltip: 'Reset to Defaults',
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            children: configs.map((config) {
              final currentValue = configState.values[config.id] ?? config.currentValue;
              final isOptimal = currentValue >= config.optimalMin && currentValue <= config.optimalMax;

              return Padding(
                padding: const EdgeInsets.only(bottom: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(config.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: (isOptimal ? AppTheme.success : AppTheme.warning).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            currentValue.toStringAsFixed(0),
                            style: TextStyle(
                              color: isOptimal ? AppTheme.success : AppTheme.warning,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: AppTheme.primary,
                        inactiveTrackColor: AppTheme.border,
                        thumbColor: AppTheme.primary,
                        overlayColor: AppTheme.primary.withValues(alpha: 0.2),
                        valueIndicatorColor: AppTheme.surfaceElevated,
                        valueIndicatorTextStyle: const TextStyle(color: Colors.white),
                      ),
                      child: Slider(
                        value: currentValue,
                        min: config.min,
                        max: config.max,
                        divisions: (config.max - config.min).toInt(),
                        label: currentValue.toStringAsFixed(0),
                        onChanged: (value) {
                          ref.read(infraConfigProvider.notifier).updateValue(config.id, value);
                        },
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${config.min.toInt()}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 10)),
                        Text(
                          'Optimal: ${config.optimalMin.toInt()} - ${config.optimalMax.toInt()}',
                          style: const TextStyle(color: AppTheme.textMuted, fontSize: 10, fontStyle: FontStyle.italic),
                        ),
                        Text('${config.max.toInt()}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 10)),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
