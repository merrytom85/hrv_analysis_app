/// Model for a single HRV measurement
class HRVDataPoint {
  final DateTime timestamp;
  final int heartRateVariability; // in milliseconds
  final int heartRate;
  final String? source; // HealthKit, Health Connect, etc.

  HRVDataPoint({
    required this.timestamp,
    required this.heartRateVariability,
    required this.heartRate,
    this.source,
  });

  @override
  String toString() =>
      'HRVDataPoint(timestamp: $timestamp, hrv: $heartRateVariability, hr: $heartRate)';
}

/// Model for HRV analysis results
class HRVAnalysis {
  final double averageHRV;
  final double standardDeviation;
  final double trend; // positive = improving, negative = declining
  final String capacityLevel; // Low, Moderate, High
  final String capabilityLevel; // Rest, Base, Build, Peak
  final List<String> recommendations;
  final DateTime analysisDate;

  HRVAnalysis({
    required this.averageHRV,
    required this.standardDeviation,
    required this.trend,
    required this.capacityLevel,
    required this.capabilityLevel,
    required this.recommendations,
    required this.analysisDate,
  });
}

/// Capacity levels based on HRV values
enum CapacityLevel {
  low,
  moderate,
  high,
}

/// Training capability levels based on HRV trends
enum CapabilityLevel {
  rest,
  base,
  build,
  peak,
}
