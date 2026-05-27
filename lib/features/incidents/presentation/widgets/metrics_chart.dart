import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../shared/theme/app_theme.dart';

class MetricsChart extends StatelessWidget {
  final List<FlSpot> errorRates;
  final List<FlSpot> latencies;
  final void Function(int index, String metricType)? onSpotTapped;

  const MetricsChart({
    super.key,
    required this.errorRates,
    required this.latencies,
    this.onSpotTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildChart(
          title: 'ERROR RATE (%)',
          metricType: 'error_rate',
          spots: errorRates,
          color: AppTheme.error,
          maxY: 100,
        ),
        if (latencies.isNotEmpty) ...[
          const SizedBox(height: 24),
          _buildChart(
            title: 'LATENCY (ms)',
            metricType: 'latency',
            spots: latencies,
            color: Colors.orange,
          ),
        ],
      ],
    );
  }

  Widget _buildChart({
    required String title,
    required String metricType,
    required List<FlSpot> spots,
    required Color color,
    double? maxY,
  }) {
    if (spots.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
          const SizedBox(height: 8),
          const Center(child: Text('No data available', style: TextStyle(fontSize: 10, color: AppTheme.textMuted))),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: LineChart(
            LineChartData(
              maxY: maxY,
              minY: 0,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: AppTheme.border.withValues(alpha: 0.1),
                  strokeWidth: 1,
                ),
              ),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              lineTouchData: LineTouchData(
                touchCallback: (FlTouchEvent event, LineTouchResponse? touchResponse) {
                  if (event is FlTapUpEvent && touchResponse != null && touchResponse.lineBarSpots != null) {
                    final spotIndex = touchResponse.lineBarSpots!.first.spotIndex;
                    if (onSpotTapped != null) {
                      onSpotTapped!(spotIndex, metricType);
                    }
                  }
                },
                handleBuiltInTouches: true,
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: color,
                  barWidth: 2,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, barData, index) {
                      return FlDotCirclePainter(
                        radius: 3,
                        color: color,
                        strokeWidth: 1,
                        strokeColor: AppTheme.surface,
                      );
                    },
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    color: color.withValues(alpha: 0.1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

