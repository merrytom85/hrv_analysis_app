import 'package:flutter/material.dart';
import '../models/hrv_models.dart';

/// Widget displaying HRV analysis summary in card format
class AnalysisCardWidget extends StatelessWidget {
  final HRVAnalysis analysis;

  const AnalysisCardWidget({
    Key? key,
    required this.analysis,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today\'s Analysis',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      _formatDate(analysis.analysisDate),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: Colors.grey),
                    ),
                  ],
                ),
                _getCapacityIcon(analysis.capacityLevel),
              ],
            ),
            
            const SizedBox(height: 24),

            // Main Metrics Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: [
                _MetricTile(
                  label: 'Average HRV',
                  value: analysis.averageHRV.toStringAsFixed(1),
                  unit: 'ms',
                  color: colorScheme.primary,
                ),
                _MetricTile(
                  label: 'Std Dev',
                  value: analysis.standardDeviation.toStringAsFixed(1),
                  unit: 'ms',
                  color: colorScheme.secondary,
                ),
                _MetricTile(
                  label: 'Trend',
                  value: (analysis.trend > 0 ? '+' : '') +
                      analysis.trend.toStringAsFixed(1),
                  unit: '%',
                  color: analysis.trend > 0
                      ? Colors.green
                      : analysis.trend < 0
                          ? Colors.red
                          : Colors.grey,
                ),
                _MetricTile(
                  label: 'Capacity',
                  value: analysis.capacityLevel,
                  unit: '',
                  color: _getCapacityColor(analysis.capacityLevel),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Capability Level
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getCapabilityColor(analysis.capabilityLevel),
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _getCapabilityColor(analysis.capabilityLevel),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _getCapabilityIcon(analysis.capabilityLevel),
                    color: _getCapabilityColor(analysis.capabilityLevel),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Training Capability',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      Text(
                        analysis.capabilityLevel,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                          color: _getCapabilityColor(analysis.capabilityLevel),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Icon _getCapacityIcon(String level) {
    switch (level) {
      case 'High':
        return const Icon(Icons.favorite, color: Colors.green, size: 32);
      case 'Moderate':
        return const Icon(Icons.favorite_border, color: Colors.orange, size: 32);
      default:
        return const Icon(Icons.favorite_border, color: Colors.red, size: 32);
    }
  }

  Color _getCapacityColor(String level) {
    switch (level) {
      case 'High':
        return Colors.green;
      case 'Moderate':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  Color _getCapabilityColor(String level) {
    switch (level) {
      case 'Peak':
        return Colors.green;
      case 'Build':
        return Colors.blue;
      case 'Base':
        return Colors.orange;
      case 'Rest':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getCapabilityIcon(String level) {
    switch (level) {
      case 'Peak':
        return Icons.trending_up;
      case 'Build':
        return Icons.trending_up;
      case 'Base':
        return Icons.trending_flat;
      case 'Rest':
        return Icons.trending_down;
      default:
        return Icons.help;
    }
  }
}

/// Individual metric tile
class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: Colors.grey),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(color: color, fontWeight: FontWeight.bold),
              ),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 4),
                Text(
                  unit,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: color),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
