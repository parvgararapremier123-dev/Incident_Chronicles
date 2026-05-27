import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../providers/note_providers.dart';
import '../../data/models/note.dart';
import '../../../logs/providers/log_providers.dart';
import '../../../logs/data/models/log_entry.dart';

class NotebookPanel extends ConsumerStatefulWidget {
  final String incidentId;
  const NotebookPanel({super.key, required this.incidentId});

  @override
  ConsumerState<NotebookPanel> createState() => _NotebookPanelState();
}

class _NotebookPanelState extends ConsumerState<NotebookPanel> {
  final _textController = TextEditingController();
  Note? _currentNote;

  @override
  void initState() {
    super.initState();
    _loadNote();
  }

  Future<void> _loadNote() async {
    final note = await ref.read(noteProvider(widget.incidentId).future);
    if (note != null && mounted) {
      setState(() {
        _currentNote = note;
        _textController.text = note.content;
      });
    }
  }

  Future<void> _saveNote() async {
    final content = _textController.text;
    final note = Note(
      id: _currentNote?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      userId: 'user_1',
      incidentId: widget.incidentId,
      content: content,
      updatedAt: DateTime.now(),
    );
    await ref.read(noteRepositoryProvider).saveNote(note);
    _currentNote = note;
    ref.invalidate(noteProvider(widget.incidentId));
  }

  List<String> _extractLogLinks(String text) {
    final regex = RegExp(r'log:([a-zA-Z0-9_]+)');
    return regex.allMatches(text).map((m) => m.group(0)!).toSet().toList();
  }

  void _insertText(String text) {
    final currentText = _textController.text;
    final selection = _textController.selection;
    
    String newText;
    int newOffset;

    if (selection.isValid && selection.start != selection.end) {
      newText = currentText.replaceRange(selection.start, selection.end, text);
      newOffset = selection.start + text.length;
    } else if (selection.isValid) {
      newText = currentText.insert(selection.start, text);
      newOffset = selection.start + text.length;
    } else {
      newText = currentText + text;
      newOffset = newText.length;
    }

    _textController.text = newText;
    _textController.selection = TextSelection.collapsed(offset: newOffset);
    _saveNote();
  }

  Future<void> _showAttachEvidenceDialog() async {
    final pinnedLogs = await ref.read(logRepositoryProvider).getPinnedLogs(widget.incidentId);

    if (!mounted) return;

    if (pinnedLogs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No pinned logs found. Pin some logs as evidence first!')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ATTACH PINNED EVIDENCE'),
        backgroundColor: AppTheme.surfaceElevated,
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: pinnedLogs.length,
            separatorBuilder: (_, __) => const Divider(color: AppTheme.border),
            itemBuilder: (context, index) {
              final log = pinnedLogs[index];
              return ListTile(
                title: Text(log.message, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                subtitle: Text('${log.timestamp.hour}:${log.timestamp.minute}:${log.timestamp.second} | ${log.service}', style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
                onTap: () {
                  final logText = '\n--- EVIDENCE ---\nTime: ${log.timestamp}\nService: ${log.service}\nLog: ${log.message}\n----------------\n';
                  _insertText(logText);
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
        ],
      ),
    );
  }

  Widget _buildDetectedLinks() {
    final links = _extractLogLinks(_textController.text);
    if (links.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('DETECTED EVIDENCE LINKS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primary)),
        const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: links.map((link) {
                final logId = link.split(':')[1];
                return ActionChip(
                  avatar: const Icon(Icons.link, size: 12, color: AppTheme.primary),
                  label: Text(link, style: const TextStyle(fontSize: 10, fontFamily: 'monospace')),
                  backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                  onPressed: () {
                    Navigator.pop(context);
                    context.push('/incident/${widget.incidentId}/logs?logId=$logId');
                  },
                );
              }).toList(),
            ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pastHypothesesAsync = ref.watch(pastFailedHypothesesProvider(widget.incidentId));

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('EVIDENCE NOTEBOOK', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primary)),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.attachment),
                    onPressed: _showAttachEvidenceDialog,
                    tooltip: 'Attach Pinned Log',
                  ),
                  IconButton(
                    icon: const Icon(Icons.save),
                    onPressed: _saveNote,
                    tooltip: 'Save Note',
                  ),
                ],
              )
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TextField(
              controller: _textController,
              maxLines: null,
              expands: true,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: InputDecoration(
                hintText: 'Jot down your thoughts, anomalies found in logs, or potential root causes...',
                hintStyle: TextStyle(color: AppTheme.textMuted.withValues(alpha: 0.5)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppTheme.border),
                ),
                filled: true,
                fillColor: AppTheme.surface,
              ),
              onChanged: (_) => _saveNote(), // Auto-save
            ),
          ),
          const SizedBox(height: 16),
          _buildDetectedLinks(),
          const SizedBox(height: 16),
          const Text('PAST FAILED HYPOTHESES', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.error)),
          const SizedBox(height: 8),
          pastHypothesesAsync.when(
            data: (hypotheses) {
              if (hypotheses.isEmpty) return const Text('No past attempts for this incident.', style: TextStyle(color: AppTheme.textMuted));
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: hypotheses.map((h) => Chip(
                  label: Text(h, style: const TextStyle(fontSize: 12)),
                  backgroundColor: AppTheme.error.withValues(alpha: 0.1),
                  side: BorderSide(color: AppTheme.error.withValues(alpha: 0.5)),
                )).toList(),
              );
            },
            loading: () => const CircularProgressIndicator(),
            error: (_, __) => const Text('Error loading past attempts'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }
}

extension StringExtension on String {
  String insert(int index, String other) {
    return (StringBuffer()
          ..write(substring(0, index))
          ..write(other)
          ..write(substring(index)))
        .toString();
  }
}

