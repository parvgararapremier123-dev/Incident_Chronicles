import 'package:flutter/material.dart';
import '../../../../shared/theme/app_theme.dart';

class FilterBar extends StatelessWidget {
  final List<String> levels;
  final String? activeLevel;
  final Function(String?) onToggleLevel;

  const FilterBar({
    super.key,
    required this.levels,
    required this.activeLevel,
    required this.onToggleLevel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: AppTheme.surface,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            FilterChip(
              label: const Text('ALL'),
              selected: activeLevel == null,
              onSelected: (_) => onToggleLevel(null),
              backgroundColor: AppTheme.surfaceElevated,
              selectedColor: AppTheme.primary.withValues(alpha: 0.2),
              checkmarkColor: AppTheme.primary,
              labelStyle: TextStyle(
                color: activeLevel == null ? AppTheme.primary : AppTheme.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            ...levels.map((level) {
              final isActive = activeLevel == level;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: FilterChip(
                  label: Text(level),
                  selected: isActive,
                  onSelected: (_) => onToggleLevel(level),
                  backgroundColor: AppTheme.surfaceElevated,
                  selectedColor: AppTheme.logLevelColor(level).withValues(alpha: 0.2),
                  checkmarkColor: AppTheme.logLevelColor(level),
                  labelStyle: TextStyle(
                    color: isActive ? AppTheme.logLevelColor(level) : AppTheme.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
