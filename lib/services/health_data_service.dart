Future<List<HRVDataPoint>> getHRVData({
  int daysBack = 7,
  bool includeHeartRate = true,
}) async {
  try {
    final endDate = DateTime.now();
    final startDate = endDate.subtract(Duration(days: daysBack));

    logger.i('Fetching HRV data from $startDate to $endDate');

    // Add timeout to prevent hanging
    final horvData = await health.getHealthDataFromTypes(
      types: [HealthDataType.HEART_RATE_VARIABILITY],
      startTime: startDate,
      endTime: endDate,
    ).timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        logger.w('Health data fetch timed out');
        return [];
      },
    );

    // ... rest of the method
  } catch (e) {
    logger.e('Error fetching HRV data: $e');
    return [];
  }
}