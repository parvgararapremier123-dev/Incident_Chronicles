import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../shared/theme/app_theme.dart';

class ReadinessRadarChart extends StatelessWidget {
  final Map<String, dynamic> stats;

  const ReadinessRadarChart({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    // Normalizing values to 0.0 - 1.0 range for the radar chart
    
    // Speed: MTTR. Assuming < 60s is 1.0, > 300s is 0.2
    double rawMttr = (stats['mttr'] ?? 300).toDouble();
    double speed = (1.0 - (rawMttr - 60) / 240).clamp(0.2, 1.0);
    if (rawMttr == 0) speed = 0.5; // No data yet

    // Precision: Optimal Rate (0-100%)
    double precision = ((stats['optimalRate'] ?? 0) / 100.0).clamp(0.1, 1.0);

    // Breadth: Expert Tags. Assuming 5+ is 1.0
    double breadth = ((stats['expertTags'] ?? 0) / 5.0).clamp(0.1, 1.0);

    // Depth: Avg Pinned logs. Assuming 3+ is 1.0
    double depth = ((stats['avgPinned'] ?? 0) / 3.0).clamp(0.1, 1.0);

    // Reliability: Perfect Solutions. Assuming 10+ is 1.0
    double reliability = ((stats['perfectSolutions'] ?? 0) / 10.0).clamp(0.1, 1.0);

    return AspectRatio(
      aspectRatio: 1.3,
      child: RadarChart(
        RadarChartData(
          radarShape: RadarShape.polygon,
          dataSets: [
            RadarDataSet(
              fillColor: AppTheme.primary.withValues(alpha: 0.2),
              borderColor: AppTheme.primary,
              entryRadius: 3,
              dataEntries: [
                RadarEntry(value: speed),
                RadarEntry(value: precision),
                RadarEntry(value: breadth),
                RadarEntry(value: depth),
                RadarEntry(value: reliability),
              ],
              borderWidth: 2,
            ),
          ],
          radarBackgroundColor: Colors.transparent,
          radarBorderData: const BorderSide(color: AppTheme.border, width: 1),
          gridBorderData: const BorderSide(color: AppTheme.border, width: 1),
          tickBorderData: const BorderSide(color: Colors.transparent),
          ticksTextStyle: const TextStyle(color: Colors.transparent),
          getTitle: (index, angle) {
            switch (index) {
              case 0: return RadarChartTitle(text: 'SPEED', angle: angle);
              case 1: return RadarChartTitle(text: 'PRECISION', angle: angle);
              case 2: return RadarChartTitle(text: 'BREADTH', angle: angle);
              case 3: return RadarChartTitle(text: 'DEPTH', angle: angle);
              case 4: return RadarChartTitle(text: 'RELIABILITY', angle: angle);
              default: return const RadarChartTitle(text: '');
            }
          },
          titleTextStyle: const TextStyle(color: AppTheme.textMuted, fontSize: 10, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
