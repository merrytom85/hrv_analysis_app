import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/hrv_models.dart';

/// Widget displaying HRV data as a line chart
class HRVChartWidget extends StatelessWidget {
  final List<HRVDataPoint> dataPoints;

  const HRVChartWidget({
    Key? key,
    required this.dataPoints,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (dataPoints.isEmpty) {
      return Container(
        height: 300,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            'No data available',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    final sortedPoints = List<HRVDataPoint>.from(dataPoints)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    // Get last 7 days of data
    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
    final recentPoints = sortedPoints
        .where((p) => p.timestamp.isAfter(sevenDaysAgo))
        .toList();

    if (recentPoints.isEmpty) {
      return Container(
        height: 300,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            'No data for the last 7 days',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    final spots = <FlSpot>[];
    final now = DateTime.now();

    for (int i = 0; i < recentPoints.length; i++) {
      final point = recentPoints[i];
      final daysDiff = now.difference(point.timestamp).inDays.toDouble();
      spots.add(FlSpot(daysDiff, point.heartRateVariability.toDouble()));
    }

    final maxHRV = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) + 10;
    final minHRV = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b) - 10;

    return Container(
      height: 300,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      padding: const EdgeInsets.all(16),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: true,
            verticalInterval: 1,
            horizontalInterval: ((maxHRV - minHRV) / 5).roundToDouble(),
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Colors.grey.shade200,
                strokeWidth: 0.5,
              );
            },
            getDrawingVerticalLine: (value) {
              return FlLine(
                color: Colors.grey.shade200,
                strokeWidth: 0.5,
              );
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (value, meta) {
                  final days = (7 - value.toInt()).toString();
                  return Text(
                    days == '0' ? 'Today' : '$days days ago',
                    style: const TextStyle(fontSize: 10),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: const TextStyle(fontSize: 10),
                  );
                },
                reservedSize: 40,
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(color: Colors.grey.shade300),
          ),
          minX: 0,
          maxX: 7,
          minY: minHRV,
          maxY: maxHRV,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: Colors.blue,
              barWidth: 2,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, bar, index) {
                  return FlDotCirclePainter(
                    radius: 3,
                    color: Colors.blue,
                    strokeWidth: 0,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.blue.withOpacity(0.1),
              ),
            ),
          ],
          clipData: const FlClipData.all(),
          showingTooltipIndicators: [],
        ),
      ),
    );
  }
}
