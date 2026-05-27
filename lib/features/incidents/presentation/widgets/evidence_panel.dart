import 'package:flutter/material.dart';
import '../../../logs/data/models/log_entry.dart';

typedef VoidFunction = void Function(String logId);

class EvidencePanel extends StatelessWidget {
  final List<LogEntry> pinnedLogs;
  final VoidFunction onRemovePin;

  const EvidencePanel({
    super.key,
    required this.pinnedLogs,
    required this.onRemovePin,
  });

  @override
  Widget build(BuildContext context) {
    if (pinnedLogs.isEmpty) {
      return const Center(child: Text('No evidence pinned yet.'));
    }
    
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: pinnedLogs.length,
      itemBuilder: (context, index) {
        final log = pinnedLogs[index];
        return ListTile(
          leading: const Icon(Icons.push_pin, color: Colors.blue),
          title: Text(log.message, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(log.timestamp.toLocal().toString()),
          trailing: IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: () => onRemovePin(log.id),
          ),
        );
      },
    );
  }
}
