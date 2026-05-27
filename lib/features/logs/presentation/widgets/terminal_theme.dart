import 'package:flutter/material.dart';

class TerminalTheme {
  final String name;
  final Color background;
  final Color foreground;
  final Color accent;
  final String fontFamily;

  const TerminalTheme({
    required this.name,
    required this.background,
    required this.foreground,
    required this.accent,
    this.fontFamily = 'monospace',
  });

  static const TerminalTheme matrix = TerminalTheme(
    name: 'Matrix',
    background: Colors.black,
    foreground: Color(0xFF00FF41),
    accent: Color(0xFF008F11),
  );

  static const TerminalTheme dracula = TerminalTheme(
    name: 'Dracula',
    background: Color(0xFF282A36),
    foreground: Color(0xFFF8F8F2),
    accent: Color(0xFFBD93F9),
  );

  static const TerminalTheme solarized = TerminalTheme(
    name: 'Solarized',
    background: Color(0xFF002B36),
    foreground: Color(0xFF839496),
    accent: Color(0xFF268BD2),
  );

  static const TerminalTheme ubuntu = TerminalTheme(
    name: 'Ubuntu',
    background: Color(0xFF300A24),
    foreground: Colors.white,
    accent: Color(0xFFE95420),
  );

  static const List<TerminalTheme> all = [matrix, dracula, solarized, ubuntu];
}
