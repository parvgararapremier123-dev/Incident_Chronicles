import 'package:flutter/material.dart';
import '../../data/models/incident.dart';
import '../../../../shared/theme/app_theme.dart';
import 'package:flutter_animate/flutter_animate.dart';

class IncidentNode extends StatelessWidget {
  final Incident incident;
  final bool isLocked;
  final bool isLast;
  final VoidCallback? onTap;

  const IncidentNode({
    super.key,
    required this.incident,
    this.isLocked = false,
    this.isLast = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = incident.status == 'completed';

    Color nodeColor;
    IconData nodeIcon;

    if (isLocked) {
      nodeColor = AppTheme.textMuted.withValues(alpha: 0.3);
      nodeIcon = Icons.lock_outline;
    } else if (isCompleted) {
      nodeColor = AppTheme.success;
      nodeIcon = Icons.check;
    } else {
      nodeColor = incident.isBoss ? Colors.purpleAccent : AppTheme.primary;
      nodeIcon = incident.isBoss ? Icons.security : Icons.play_arrow;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline indicator
          SizedBox(
            width: 60,
            child: Column(
              children: [
                Container(
                  width: incident.isBoss ? 40 : 32,
                  height: incident.isBoss ? 40 : 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: nodeColor.withValues(alpha: 0.2),
                    border: Border.all(color: nodeColor, width: incident.isBoss ? 3 : 2),
                    boxShadow: incident.isBoss && !isLocked && !isCompleted
                        ? [BoxShadow(color: nodeColor.withValues(alpha: 0.5), blurRadius: 10, spreadRadius: 2)]
                        : [],
                  ),
                  child: Icon(nodeIcon, size: incident.isBoss ? 20 : 16, color: nodeColor),
                ).animate(
                  target: incident.isBoss && !isLocked && !isCompleted ? 1 : 0,
                  onPlay: (controller) => controller.repeat(),
                 )
                 .shimmer(duration: 2.seconds, color: nodeColor.withValues(alpha: 0.5)),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: isLocked ? AppTheme.textMuted.withValues(alpha: 0.3) : nodeColor.withValues(alpha: 0.5),
                    ),
                  ),
              ],
            ),
          ),
          
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 32.0),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: incident.isBoss && !isLocked 
                      ? Border.all(color: nodeColor.withValues(alpha: 0.5), width: 2)
                      : Border.all(color: Colors.transparent),
                ),
                child: Card(
                  color: isLocked ? AppTheme.surface.withValues(alpha: 0.5) : AppTheme.surface,
                  elevation: isLocked ? 0 : 2,
                  margin: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: InkWell(
                    onTap: isLocked ? null : onTap,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: _getSeverityColor(incident.severity).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: _getSeverityColor(incident.severity).withValues(alpha: 0.5)),
                                    ),
                                    child: Text(
                                      incident.severity,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: _getSeverityColor(incident.severity),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  if (incident.isBoss) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.purpleAccent.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.5)),
                                      ),
                                      child: const Text(
                                        'BOSS',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.purpleAccent,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (isCompleted)
                                const Row(
                                  children: [
                                    Icon(Icons.star, color: Colors.amber, size: 16),
                                    Icon(Icons.star, color: Colors.amber, size: 16),
                                    Icon(Icons.star, color: Colors.amber, size: 16),
                                  ],
                                )
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            incident.title,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: isLocked ? AppTheme.textMuted : AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            incident.description,
                            style: AppTheme.darkTheme.textTheme.bodyMedium?.copyWith(
                              color: isLocked ? AppTheme.textMuted : AppTheme.textSecondary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toUpperCase()) {
      case 'CRITICAL':
        return AppTheme.error;
      case 'HIGH':
        return Colors.orange;
      case 'MEDIUM':
        return AppTheme.warning;
      case 'LOW':
        return AppTheme.success;
      default:
        return AppTheme.textMuted;
    }
  }
}
