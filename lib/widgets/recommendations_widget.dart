import 'package:flutter/material.dart';

/// Widget displaying personalized HRV recommendations
class RecommendationsWidget extends StatelessWidget {
  final List<String> recommendations;

  const RecommendationsWidget({
    Key? key,
    required this.recommendations,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(
            recommendations.length,
            (index) => Padding(
              padding: EdgeInsets.only(bottom: index < recommendations.length - 1 ? 12 : 0),
              child: _RecommendationItem(
                text: recommendations[index],
                index: index,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Individual recommendation item
class _RecommendationItem extends StatelessWidget {
  final String text;
  final int index;

  const _RecommendationItem({
    required this.text,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: _getColor(index).withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Icon(
              _getIcon(index),
              color: _getColor(index),
              size: 18,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getColor(int index) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
    ];
    return colors[index % colors.length];
  }

  IconData _getIcon(int index) {
    final icons = [
      Icons.favorite,
      Icons.fitness_center,
      Icons.sleep,
      Icons.trending_up,
      Icons.warning,
      Icons.check_circle,
    ];
    return icons[index % icons.length];
  }
}
