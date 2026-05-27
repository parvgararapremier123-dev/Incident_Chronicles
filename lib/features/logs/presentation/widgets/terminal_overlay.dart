import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/theme/app_theme.dart';
import '../../domain/command_parser.dart';
import '../../data/models/log_entry.dart';
import '../../providers/log_providers.dart';
import 'terminal_theme.dart';

class TerminalOverlay extends ConsumerStatefulWidget {
  final List<LogEntry> logs;
  final VoidCallback onClose;

  const TerminalOverlay({super.key, required this.logs, required this.onClose});

  @override
  ConsumerState<TerminalOverlay> createState() => _TerminalOverlayState();
}

class _TerminalOverlayState extends ConsumerState<TerminalOverlay> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  final List<String> _history = [];
  late CommandParser _parser;

  @override
  void initState() {
    super.initState();
    _parser = CommandParser(widget.logs);
    _history.add('--- INCIDENT CHRONICLES SIMULATED TERMINAL v1.2 ---');
    _history.add('System: ALL LOG DATA LOADED INTO BUFFER');
    _history.add('Type "help" to see available commands.');
    _history.add('');
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  void _handleCommand(String input) {
    if (input.trim().isEmpty) return;

    final result = _parser.parse(input);

    setState(() {
      if (result.clearTerminal) {
        _history.clear();
      } else {
        _history.add('> $input');
        if (result.output.isNotEmpty) {
          _history.add(result.output);
        }
      }
      _inputController.clear();
    });

    // Auto-scroll to bottom
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(terminalThemeProvider);

    return Container(
      color: theme.background.withValues(alpha: 0.98),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            color: AppTheme.surfaceElevated,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.terminal, size: 16, color: theme.accent),
                    const SizedBox(width: 8),
                    const Text('root@chronicles-investigator:~', style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: AppTheme.textPrimary)),
                  ],
                ),
                Row(
                  children: [
                    DropdownButton<TerminalTheme>(
                      value: theme,
                      underline: const SizedBox.shrink(),
                      dropdownColor: AppTheme.surfaceElevated,
                      onChanged: (newTheme) {
                        if (newTheme != null) {
                          ref.read(terminalThemeProvider.notifier).state = newTheme;
                        }
                      },
                      items: TerminalTheme.all.map((t) => DropdownMenuItem(
                        value: t,
                        child: Text(t.name.toUpperCase(), style: TextStyle(color: t.accent, fontSize: 10, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
                      )).toList(),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.close, size: 16),
                      onPressed: widget.onClose,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                )
              ],
            ),
          ),
          
          // Output Area
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _history.length,
              itemBuilder: (context, index) {
                final line = _history[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Text(
                    line,
                    style: TextStyle(
                      fontFamily: theme.fontFamily,
                      fontSize: 13,
                      color: line.startsWith('>') ? theme.accent : theme.foreground,
                      height: 1.2,
                    ),
                  ),
                );
              },
            ),
          ),

          // Input Area
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: theme.accent.withValues(alpha: 0.3), width: 1)),
            ),
            child: Row(
              children: [
                Text('>', style: TextStyle(color: theme.accent, fontFamily: 'monospace', fontWeight: FontWeight.bold)),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    focusNode: _focusNode,
                    onSubmitted: _handleCommand,
                    style: TextStyle(fontFamily: theme.fontFamily, color: theme.foreground, fontSize: 13),
                    cursorColor: theme.accent,
                    decoration: const InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }
}
