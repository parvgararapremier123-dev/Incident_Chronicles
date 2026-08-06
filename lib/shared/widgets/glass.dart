import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Ambient backdrop for the whole app. Paints a dark gradient with a few soft
/// colored "aurora" glows so the frosted [GlassCard]s layered on top have
/// something to blur — the essence of the glassmorphism look.
class GlassBackground extends StatelessWidget {
  final Widget child;
  const GlassBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B0F16), Color(0xFF0D1117), Color(0xFF10151F)],
        ),
      ),
      child: Stack(
        children: [
          // Two calm, low-opacity glows for a subtle sense of depth — kept
          // gentle so text stays readable (simplicity over spectacle).
          const Positioned(top: -140, left: -90, child: _Glow(color: AppTheme.primary, size: 300)),
          const Positioned(bottom: -160, right: -90, child: _Glow(color: Color(0xFFBC8CFF), size: 300)),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  final Color color;
  final double size;
  const _Glow({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: 0.10), color.withValues(alpha: 0.0)],
          ),
        ),
      ),
    );
  }
}

/// A frosted-glass panel: a rounded, translucent surface with a real backdrop
/// blur, a subtle top-light gradient, and a hairline border. Drop-in
/// replacement for the app's `Container` cards.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blur;
  final Color? accent;
  final bool highlight;
  final VoidCallback? onTap;
  final double? width;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 16,
    this.blur = 10,
    this.accent,
    this.highlight = false,
    this.onTap,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    // A semi-opaque dark base keeps text fully legible; a faint accent wash at
    // the top-left gives the frosted feel without hurting contrast.
    final Color base = const Color(0xFF161B22).withValues(alpha: highlight ? 0.74 : 0.64);
    final Color topWash = Color.alphaBlend(
      (accent ?? Colors.white).withValues(alpha: highlight ? 0.16 : 0.07),
      base,
    );
    final Color borderColor = (accent ?? Colors.white).withValues(alpha: highlight ? 0.34 : 0.14);

    final card = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          width: width,
          padding: padding,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [topWash, base],
            ),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: borderColor, width: 1),
            boxShadow: [
              if (highlight && accent != null)
                BoxShadow(color: accent!.withValues(alpha: 0.18), blurRadius: 20, spreadRadius: -8),
            ],
          ),
          child: child,
        ),
      ),
    );

    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(borderRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(borderRadius),
        onTap: onTap,
        child: card,
      ),
    );
  }
}

/// A translucent, blurred [AppBar] that lets the ambient background show
/// through — the frosted top bar that ties the glass theme together.
AppBar glassAppBar({
  String? title,
  Widget? titleWidget,
  List<Widget>? actions,
  PreferredSizeWidget? bottom,
  bool automaticallyImplyLeading = true,
}) {
  return AppBar(
    title: titleWidget ?? (title != null ? Text(title) : null),
    actions: actions,
    bottom: bottom,
    automaticallyImplyLeading: automaticallyImplyLeading,
    backgroundColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    flexibleSpace: ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.04),
            border: const Border(
              bottom: BorderSide(color: Color(0x22FFFFFF), width: 1),
            ),
          ),
        ),
      ),
    ),
  );
}
