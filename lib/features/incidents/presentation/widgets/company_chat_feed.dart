import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../providers/pager_provider.dart';

class CompanyChatFeed extends ConsumerWidget {
  final String incidentId;

  const CompanyChatFeed({super.key, required this.incidentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = ref.watch(activeChatMessagesProvider(incidentId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('COMPANY CHAT (#incident-war-room)', style: AppTheme.darkTheme.textTheme.titleLarge),
            const Icon(Icons.forum_outlined, size: 18, color: AppTheme.textMuted),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          height: 300,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.border),
          ),
          child: messages.isEmpty
              ? const Center(child: Text('Waiting for team updates...', style: TextStyle(color: AppTheme.textMuted, fontStyle: FontStyle.italic)))
              : ListView.builder(
                  reverse: true, // Show latest messages at the bottom
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[messages.length - 1 - index];
                    return _buildChatMessage(context, ref, msg);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildChatMessage(BuildContext context, WidgetRef ref, PagerMessage msg) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: AppTheme.surfaceElevated,
            radius: 16,
            child: Text(msg.sender[0].toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primary)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      msg.sender,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary, fontSize: 13),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${msg.triggerAtSeconds}s',
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 10),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  msg.message,
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
                if (msg.replies != null && msg.replies!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: msg.replies!.map((reply) => ActionChip(
                      label: Text(reply.text, style: const TextStyle(fontSize: 11)),
                      backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                      padding: EdgeInsets.zero,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onPressed: () {
                        if (reply.followUp != null) {
                          final currentReplies = ref.read(activePagerRepliesProvider);
                          ref.read(activePagerRepliesProvider.notifier).state = {
                            ...currentReplies,
                            reply.followUp!.id: reply.followUp!,
                          };
                        }
                      },
                    )).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideX(begin: -0.05, end: 0);
  }
}
