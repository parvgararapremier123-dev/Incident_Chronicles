import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'widgets/filter_bar.dart';
import 'widgets/log_line_item.dart';
import '../providers/log_providers.dart';
import 'widgets/terminal_overlay.dart';
import '../../incidents/presentation/widgets/notebook_panel.dart';
import '../../incidents/providers/timer_provider.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/glass.dart';

class LogViewerScreen extends ConsumerStatefulWidget {
  final String incidentId;
  final String? initialLogId;

  const LogViewerScreen({super.key, required this.incidentId, this.initialLogId});

  @override
  ConsumerState<LogViewerScreen> createState() => _LogViewerScreenState();
}

class _LogViewerScreenState extends ConsumerState<LogViewerScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearching = false;
  bool _isTerminalMode = false;
  String? _highlightedLogId;

  @override
  void initState() {
    super.initState();
    _highlightedLogId = widget.initialLogId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(timerProvider.notifier).recordDetection();
      if (_highlightedLogId != null) {
        // Provide visual feedback for the linked log
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Jumping to evidence log...'),
            duration: Duration(seconds: 2),
            backgroundColor: AppTheme.primary,
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        ref.read(logFiltersProvider.notifier).update((state) => state.copyWith(regexSearch: ''));
      } else {
        _searchFocusNode.requestFocus();
      }
    });
  }

  void _toggleTerminal() {
    setState(() {
      _isTerminalMode = !_isTerminalMode;
      if (_isTerminalMode) {
        _isSearching = false;
      }
    });
  }

  void _showNotebook(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.7,
            child: NotebookPanel(incidentId: widget.incidentId),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filters = ref.watch(logFiltersProvider);
    final activeLevel = filters.level;
    final activeCorrelationId = filters.correlationId;
    final logsAsync = ref.watch(logsProvider(widget.incidentId));

    return Scaffold(
        backgroundColor: Colors.transparent,
        appBar: glassAppBar(
          titleWidget: _isSearching
              ? TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  decoration: const InputDecoration(
                    hintText: 'Search logs...',
                    border: InputBorder.none,
                    hintStyle: TextStyle(color: Colors.white54),
                  ),
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                  onChanged: (val) {
                    ref.read(logFiltersProvider.notifier).update((state) => state.copyWith(regexSearch: val));
                  },
                )
              : const Text('LOG CONSOLE'),
          actions: [
            if (!_isTerminalMode)
              IconButton(
                icon: Icon(_isSearching ? Icons.close : Icons.search),
                onPressed: _toggleSearch,
              ),
            IconButton(
              icon: Icon(_isTerminalMode ? Icons.list : Icons.terminal),
              tooltip: 'Toggle CLI Terminal',
              onPressed: _toggleTerminal,
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showNotebook(context),
          backgroundColor: AppTheme.primary,
          child: const Icon(Icons.edit_note, color: Colors.white),
        ),
        body: Stack(
          children: [
            Column(
              children: [
                FilterBar(
                  levels: const ['ERROR', 'WARN', 'INFO', 'DEBUG'],
                  activeLevel: activeLevel,
                  onToggleLevel: (level) {
                    ref.read(logFiltersProvider.notifier).update((state) => state.copyWith(level: state.level == level ? '' : level));
                  },
                ),
                if (activeCorrelationId != null && activeCorrelationId.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    color: AppTheme.primary.withValues(alpha: 0.1),
                    child: Row(
                      children: [
                        const Icon(Icons.filter_list, size: 16, color: AppTheme.primary),
                        const SizedBox(width: 8),
                        Text(
                          'CORRELATION ID: $activeCorrelationId',
                          style: const TextStyle(color: AppTheme.primary, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            ref.read(logFiltersProvider.notifier).update((state) => state.copyWith(correlationId: ''));
                          },
                          child: const Text('CLEAR', style: TextStyle(color: AppTheme.primary, fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: logsAsync.when(
                    data: (logs) {
                      if (logs.isEmpty) {
                        return const Center(child: Text('No logs match the current filters'));
                      }
                      return ListView.builder(
                        itemCount: logs.length,
                        itemBuilder: (context, index) {
                          final log = logs[index];
                          return LogLineItem(
                            log: log,
                            isHighlighted: _highlightedLogId == log.id,
                            onPinToggled: () async {
                              await ref.read(logRepositoryProvider).togglePin(log.id, !log.isPinned);
                              ref.invalidate(logsProvider(widget.incidentId));
                            },
                            onCorrelationIdTapped: (id) {
                              ref.read(logFiltersProvider.notifier).update((state) => state.copyWith(correlationId: id));
                            },
                            onTraceTapped: (id) {
                              context.push('/incident/${widget.incidentId}/trace/$id');
                            },
                          );
                        },
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (error, stackTrace) => Center(child: Text('Error: $error')),
                  ),
                ),
              ],
            ),
            if (_isTerminalMode)
              logsAsync.maybeWhen(
                data: (logs) => TerminalOverlay(
                  logs: logs,
                  onClose: _toggleTerminal,
                ),
                orElse: () => const SizedBox.shrink(),
              ),
          ],
        ),
    );
  }
}
