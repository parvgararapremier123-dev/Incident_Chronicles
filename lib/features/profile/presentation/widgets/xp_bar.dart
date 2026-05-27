import 'package:flutter/material.dart';
import '../../../../shared/theme/app_theme.dart';

class XPBar extends StatelessWidget {
  final int currentXP;
  final int level;

  const XPBar({
    super.key,
    required this.currentXP,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    final xpForNextLevel = level * 500;
    final progress = (currentXP % 500) / 500;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('LEVEL $level', style: AppTheme.darkTheme.textTheme.titleLarge),
            Text('$currentXP / $xpForNextLevel XP', style: AppTheme.darkTheme.textTheme.bodyMedium),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: AppTheme.surfaceElevated,
            valueColor: const AlwaysStoppedAnimation(AppTheme.primary),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}
