import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Core palette
  static const Color background = Color(0xFF0D1117);      // GitHub-dark bg
  static const Color surface = Color(0xFF161B22);        // Cards, panels
  static const Color surfaceElevated = Color(0xFF21262D); // Inputs, chips
  static const Color surfaceLight = Color(0xFF2D333B);    // Lighter surface
  static const Color border = Color(0xFF30363D);
  static const Color primary = Color(0xFF58A6FF);         // Accent blue
  static const Color success = Color(0xFF3FB950);        // Green
  static const Color warning = Color(0xFFD29922);        // Yellow/amber
  static const Color error = Color(0xFFF85149);          // Red
  static const Color info = Color(0xFF388BFD);           // Blue/info
  static const Color textPrimary = Color(0xFFC9D1D9);
  static const Color textSecondary = Color(0xFF8B949E);
  static const Color textMuted = Color(0xFF6E7681);

  // Glassmorphism tokens. Frosted panels use translucent white over the
  // ambient [GlassBackground] gradient (see shared/widgets/glass.dart).
  static const Color glassTint = Color(0x14FFFFFF);   // ~8% white
  static const Color glassBorder = Color(0x24FFFFFF); // ~14% white

  static ThemeData darkTheme = ThemeData.dark().copyWith(
    // Transparent so the app-wide GlassBackground gradient shows through every
    // screen; individual frosted surfaces are built with GlassCard.
    scaffoldBackgroundColor: Colors.transparent,
    colorScheme: const ColorScheme.dark(
      primary: primary,
      secondary: warning,
      surface: surface,
      error: error,
      onPrimary: Colors.white,
      onSurface: textPrimary,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: textPrimary,
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: border),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: border,
      thickness: 1,
      space: 1,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: surfaceElevated,
      disabledColor: surface,
      selectedColor: primary.withValues(alpha: 0.2),
      secondarySelectedColor: primary.withValues(alpha: 0.2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      labelStyle: const TextStyle(color: textPrimary, fontSize: 12),
      secondaryLabelStyle: const TextStyle(color: primary, fontSize: 12),
      brightness: Brightness.dark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: border),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    textTheme: TextTheme(
      displayLarge: GoogleFonts.inter(
        fontSize: 32, fontWeight: FontWeight.bold, color: textPrimary,
      ),
      headlineMedium: GoogleFonts.inter(
        fontSize: 24, fontWeight: FontWeight.bold, color: textPrimary,
      ),
      titleLarge: GoogleFonts.inter(
        fontSize: 20, fontWeight: FontWeight.w600, color: textPrimary,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16, color: textPrimary, height: 1.5,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14, color: textSecondary, height: 1.4,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 12, fontWeight: FontWeight.w500, color: textMuted,
        letterSpacing: 0.5,
      ),
    ),
  );

  static TextStyle logText = GoogleFonts.sourceCodePro(
    fontSize: 13, color: textPrimary, height: 1.4,
  );

  static Color logLevelColor(String level) => switch (level.toUpperCase()) {
    'ERROR' => error,
    'WARN' => warning,
    'DEBUG' => primary,
    _ => textMuted,
  };
}
