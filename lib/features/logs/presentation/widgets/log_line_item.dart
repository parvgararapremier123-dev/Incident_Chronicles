import 'package:flutter/material.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../data/models/log_entry.dart';

class LogLineItem extends StatelessWidget {
  final LogEntry log;
  final VoidCallback onPinToggled;
  final Function(String)? onCorrelationIdTapped;
  final Function(String)? onTraceTapped;
  final bool isHighlighted;

  const LogLineItem({
    super.key,
    required this.log,
    required this.onPinToggled,
    this.onCorrelationIdTapped,
    this.onTraceTapped,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPinToggled,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isHighlighted ? AppTheme.primary.withValues(alpha: 0.1) : null,
          border: Border(
            bottom: BorderSide(color: AppTheme.border.withValues(alpha: 0.5)),
            left: isHighlighted ? const BorderSide(color: AppTheme.primary, width: 4) : BorderSide.none,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Timestamp
                Text(
                  '${log.timestamp.hour.toString().padLeft(2, '0')}:${log.timestamp.minute.toString().padLeft(2, '0')}:${log.timestamp.second.toString().padLeft(2, '0')}',
                  style: AppTheme.darkTheme.textTheme.labelLarge,
                ),
                const SizedBox(width: 12),
                // Level badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.logLevelColor(log.level).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    log.level.toUpperCase(),
                    style: TextStyle(
                      color: AppTheme.logLevelColor(log.level),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Service tag
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Text(
                    log.service,
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10),
                  ),
                ),
                const Spacer(),
                if (log.correlationId != null && log.correlationId!.isNotEmpty) ...[
                  GestureDetector(
                    onTap: () => onCorrelationIdTapped?.call(log.correlationId!),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.link, size: 10, color: AppTheme.primary),
                          const SizedBox(width: 4),
                          Text(
                            log.correlationId!,
                            style: const TextStyle(color: AppTheme.primary, fontSize: 10, fontFamily: 'monospace'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => onTraceTapped?.call(log.correlationId!),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('TRACE', style: TextStyle(color: AppTheme.primary, fontSize: 10, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
                  ),
                ],
                const SizedBox(width: 8),
                if (log.isPinned)
                  const Icon(Icons.push_pin, size: 14, color: AppTheme.primary),
              ],
            ),
            const SizedBox(height: 4),
            // Message
            Text(
              log.message,
              style: AppTheme.logText,
            ),
          ],
        ),
      ),
    );
  }
}
