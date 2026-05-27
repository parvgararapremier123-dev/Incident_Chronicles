import 'package:flutter/material.dart';
import '../../data/models/log_entry.dart';

typedef VoidBinding = void Function();

class LogListItem extends StatelessWidget {
  final LogEntry log;
  final VoidBinding onPinToggled;

  const LogListItem({
    super.key,
    required this.log,
    required this.onPinToggled,
  });

  Color _getLevelColor(String level) {
    switch (level.toUpperCase()) {
      case 'ERROR':
        return Colors.red.shade100;
      case 'WARN':
        return Colors.yellow.shade100;
      case 'INFO':
        return Colors.blue.shade100;
      case 'DEBUG':
      default:
        return Colors.grey.shade100;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: _getLevelColor(log.level),
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ExpansionTile(
        title: Text(
          '[${log.level}] ${log.service}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          log.message,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          icon: Icon(
            log.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
            color: log.isPinned ? Colors.blue : null,
          ),
          onPressed: onPinToggled,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Timestamp: ${log.timestamp.toLocal()}'),
                if (log.correlationId != null)
                  Text('Correlation ID: ${log.correlationId}'),
                const SizedBox(height: 8),
                const Text('Full Message:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(log.message),
              ],
            ),
          )
        ],
      ),
    );
  }
}
