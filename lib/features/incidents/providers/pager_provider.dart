import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'timer_provider.dart';
import 'chaos_monkey_provider.dart';

class PagerMessage {
  final String id;
  final int triggerAtSeconds;
  final String sender;
  final String message;
  final List<PagerReply>? replies;

  PagerMessage({
    required this.id,
    required this.triggerAtSeconds,
    required this.sender,
    required this.message,
    this.replies,
  });
}

class PagerReply {
  final String text;
  final PagerMessage? followUp;

  PagerReply({required this.text, this.followUp});
}

final pagerMessagesProvider = Provider.family<List<PagerMessage>, String>((ref, incidentId) {
  if (incidentId == 'i1') {
    return [
      PagerMessage(
        id: 'msg_1_1',
        triggerAtSeconds: 5,
        sender: 'Customer Support',
        message: 'Getting multiple reports that users cannot checkout!',
        replies: [
          PagerReply(text: 'Which users?'),
          PagerReply(
            text: 'Is it localized?',
            followUp: PagerMessage(
              id: 'msg_1_1_f',
              triggerAtSeconds: 0,
              sender: 'Customer Support',
              message: 'Mainly US-East region, but spreading. Seems like all authenticated checkouts.',
            ),
          ),
        ],
      ),
      PagerMessage(
        id: 'msg_1_2',
        triggerAtSeconds: 20,
        sender: 'Lead Engineer',
        message: 'I deployed a new version of the Cart service about 10 minutes ago, could it be related?',
        replies: [
          PagerReply(
            text: 'Roll it back?',
            followUp: PagerMessage(
              id: 'msg_1_2_f',
              triggerAtSeconds: 0,
              sender: 'Lead Engineer',
              message: 'Rollback in progress. But wait, metrics show the 500s are still climbing. Might not be the Cart service.',
            ),
          ),
          PagerReply(text: 'Checking logs now.'),
        ],
      ),
    ];
  } else if (incidentId == 'i2') {
    return [
      PagerMessage(
        id: 'msg_2_1',
        triggerAtSeconds: 10,
        sender: 'Automated Alert',
        message: '[WARN] High P99 latency on db-proxy',
      ),
      PagerMessage(
        id: 'msg_2_2',
        triggerAtSeconds: 30,
        sender: 'DBA',
        message: 'Seeing a lot of slow queries piling up in the process list.',
        replies: [
          PagerReply(
            text: 'Kill them?',
            followUp: PagerMessage(
              id: 'msg_2_2_f',
              triggerAtSeconds: 0,
              sender: 'DBA',
              message: 'I can kill the longest running ones, but they are just coming back. We need to find the root cause.',
            ),
          ),
        ],
      ),
    ];
  }
  return [];
});

final activePagerRepliesProvider = StateProvider<Map<String, PagerMessage>>((ref) => {});

final activeChatMessagesProvider = Provider.family<List<PagerMessage>, String>((ref, incidentId) {
  final allMessages = ref.watch(pagerMessagesProvider(incidentId));
  final elapsedSeconds = ref.watch(timerProvider).elapsedSeconds;
  final activeReplies = ref.watch(activePagerRepliesProvider);
  final chaosHistory = ref.watch(chaosMonkeyProvider).history;

  final List<PagerMessage> triggered = allMessages.where((m) => m.triggerAtSeconds <= elapsedSeconds).toList();
  
  // Convert ChaosEvents to PagerMessages
  final chaosMessages = chaosHistory.map((c) => PagerMessage(
    id: c.id,
    triggerAtSeconds: c.startedAtSeconds,
    sender: 'Chaos Monitor',
    message: '[ALERT] ${c.title}: ${c.message}',
  )).toList();
  
  triggered.addAll(chaosMessages);
  triggered.addAll(activeReplies.values);
  
  // Sort by trigger time
  triggered.sort((a, b) => a.triggerAtSeconds.compareTo(b.triggerAtSeconds));
  
  return triggered;
});

