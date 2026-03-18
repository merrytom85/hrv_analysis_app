import 'dart:math';
import '../models/hrv_models.dart';

/// Service for analyzing HRV data and generating recommendations
class HRVAnalysisService {
  /// Calculate average HRV from data points
  static double calculateAverageHRV(List<HRVDataPoint> dataPoints) {
    if (dataPoints.isEmpty) return 0;
    final sum = dataPoints.fold<int>(
      0,
      (previous, current) => previous + current.heartRateVariability,
    );
    return sum / dataPoints.length;
  }

  /// Calculate standard deviation of HRV
  static double calculateStandardDeviation(List<HRVDataPoint> dataPoints) {
    if (dataPoints.isEmpty) return 0;
    final mean = calculateAverageHRV(dataPoints);
    final variance = dataPoints.fold<double>(
      0,
      (previous, current) =>
          previous +
          pow(current.heartRateVariability - mean, 2).toDouble(),
    ) /
        dataPoints.length;
    return sqrt(variance);
  }

  /// Calculate HRV trend (7-day moving average comparison)
  static double calculateTrend(List<HRVDataPoint> dataPoints) {
    if (dataPoints.length < 14) return 0;

    // Sort by date
    final sorted = List<HRVDataPoint>.from(dataPoints)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    // Get last 14 days
    final recentData = sorted.skip(max(0, sorted.length - 14)).toList();
    final splitPoint = recentData.length ~/ 2;

    final firstWeek = recentData.sublist(0, splitPoint);
    final secondWeek = recentData.sublist(splitPoint);

    final firstAvg = calculateAverageHRV(firstWeek);
    final secondAvg = calculateAverageHRV(secondWeek);

    if (firstAvg == 0) return 0;
    return ((secondAvg - firstAvg) / firstAvg) * 100;
  }

  /// Determine capacity level based on baseline HRV
  static String determineCapacityLevel(
    double averageHRV,
    List<HRVDataPoint>? historicalData,
  ) {
    if (historicalData != null && historicalData.isNotEmpty) {
      final allTimeAvg = calculateAverageHRV(historicalData);
      final percentile = (averageHRV / allTimeAvg) * 100;

      if (percentile >= 75) return 'High';
      if (percentile >= 50) return 'Moderate';
      return 'Low';
    }

    // Default thresholds if no historical data
    if (averageHRV >= 80) return 'High';
    if (averageHRV >= 40) return 'Moderate';
    return 'Low';
  }

  /// Determine capability level based on trend and capacity
  static String determineCapabilityLevel(
    double trend,
    String capacityLevel,
    List<HRVDataPoint>? recentData,
  ) {
    if (recentData == null || recentData.isEmpty) {
      if (trend > 5) return 'Peak';
      if (trend > 0) return 'Build';
      if (trend > -5) return 'Base';
      return 'Rest';
    }

    // Combine trend and capacity for recommendation
    if (trend > 5 && capacityLevel == 'High') {
      return 'Peak';
    } else if (trend > 0 && capacityLevel == 'Moderate') {
      return 'Build';
    } else if (trend >= -5 && capacityLevel != 'Low') {
      return 'Base';
    }
    return 'Rest';
  }

  /// Generate personalized recommendations based on HRV analysis
  static List<String> generateRecommendations(
    String capacityLevel,
    String capabilityLevel,
    double trend,
  ) {
    final recommendations = <String>[];

    // Capacity-based recommendations
    switch (capacityLevel) {
      case 'High':
        recommendations.add('Your HRV is high. You have good recovery capacity.');
        break;
      case 'Moderate':
        recommendations
            .add('Your HRV is moderate. Maintain consistent sleep and stress management.');
        break;
      case 'Low':
        recommendations.add(
            'Your HRV is low. Consider reducing training intensity and prioritize recovery.');
        break;
    }

    // Capability-based recommendations
    switch (capabilityLevel) {
      case 'Peak':
        recommendations.add('You\'re ready for high-intensity training and sport.');
        break;
      case 'Build':
        recommendations
            .add('You can handle moderate-intensity work and progressive training.');
        break;
      case 'Base':
        recommendations
            .add('Focus on foundational fitness and moderate-intensity sessions.');
        break;
      case 'Rest':
        recommendations.add('Prioritize rest and recovery. Light activity only.');
        break;
    }

    // Trend-based recommendations
    if (trend > 10) {
      recommendations.add('Your HRV is improving significantly. Great work on recovery!');
    } else if (trend < -10) {
      recommendations
          .add('Your HRV is declining. Increase sleep duration and reduce stress.');
    }

    // General recommendations
    recommendations.add('Monitor your HRV daily for best insights.');
    recommendations.add('Sleep quality directly impacts HRV - prioritize 7-9 hours.');

    return recommendations;
  }

  /// Run full HRV analysis and generate report
  static HRVAnalysis analyzeHRV(
    List<HRVDataPoint> recentData,
    List<HRVDataPoint>? historicalData,
  ) {
    final averageHRV = calculateAverageHRV(recentData);
    final stdDev = calculateStandardDeviation(recentData);
    final trend = calculateTrend(recentData);
    final capacityLevel = determineCapacityLevel(averageHRV, historicalData);
    final capabilityLevel = determineCapabilityLevel(trend, capacityLevel, recentData);
    final recommendations = generateRecommendations(capacityLevel, capabilityLevel, trend);

    return HRVAnalysis(
      averageHRV: averageHRV,
      standardDeviation: stdDev,
      trend: trend,
      capacityLevel: capacityLevel,
      capabilityLevel: capabilityLevel,
      recommendations: recommendations,
      analysisDate: DateTime.now(),
    );
  }
}
