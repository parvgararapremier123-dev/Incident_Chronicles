import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../providers/timer_provider.dart';

class StatusPageCard extends ConsumerWidget {
  final String severity;

  const StatusPageCard({super.key, required this.severity});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final elapsedSeconds = ref.watch(timerProvider).elapsedSeconds;

    String status = 'All Systems Operational';
    Color statusColor = AppTheme.success;
    IconData statusIcon = Icons.check_circle_outline;

    if (elapsedSeconds >= 15) {
      if (severity.toUpperCase() == 'CRITICAL' || severity.toUpperCase() == 'HIGH') {
        status = 'Major Service Outage';
        statusColor = AppTheme.error;
        statusIcon = Icons.error_outline;
      } else {
        status = 'Service Degraded';
        statusColor = AppTheme.warning;
        statusIcon = Icons.warning_amber_rounded;
      }
    } else if (elapsedSeconds >= 5) {
      status = 'Investigating Anomalies';
      statusColor = AppTheme.warning;
      statusIcon = Icons.search;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: statusColor.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(statusIcon, color: statusColor, size: 24),
          ).animate(key: ValueKey(status)).shimmer(duration: 2.seconds),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SYSTEM STATUS',
                  style: TextStyle(color: AppTheme.textMuted, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                ),
                const SizedBox(height: 4),
                Text(
                  status.toUpperCase(),
                  style: TextStyle(color: statusColor, fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'UPTIME',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 8, fontWeight: FontWeight.bold),
              ),
              Text(
                elapsedSeconds >= 15 ? '98.2%' : '99.99%',
                style: TextStyle(color: elapsedSeconds >= 15 ? AppTheme.error : AppTheme.success, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
