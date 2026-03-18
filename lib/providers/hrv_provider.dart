import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import '../models/hrv_models.dart';
import '../services/health_data_service.dart';
import '../services/hrv_analysis_service.dart';
import '../services/local_storage_service.dart';
import 'dart:math';

final logger = Logger();

/// Provider for managing HRV data and analysis state
class HRVProvider extends ChangeNotifier {
  final HealthDataService _healthDataService;
  final LocalStorageService _storageService;

  List<HRVDataPoint> _recentData = [];
  HRVAnalysis? _latestAnalysis;
  bool _isLoading = false;
  String? _errorMessage;

  HRVProvider({
    required HealthDataService healthDataService,
    required LocalStorageService storageService,
  })  : _healthDataService = healthDataService,
        _storageService = storageService;

  // Getters
  List<HRVDataPoint> get recentData => _recentData;
  HRVAnalysis? get latestAnalysis => _latestAnalysis;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasData => _recentData.isNotEmpty;

  /// Initialize the provider and load data
  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Load cached data first (synchronous - fast)
      _recentData = _storageService.getHRVDataForLastDays(30);
      notifyListeners(); // Show UI immediately with cached data

      // Do everything else in the background without blocking
      _initializeAsync();
    } catch (e) {
      _errorMessage = 'Failed to initialize: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Background initialization without blocking UI
  void _initializeAsync() async {
    try {
      // Try to get real data first
      bool gotRealData = false;
      
      try {
        final hasPermissions = await _healthDataService.hasHealthPermissions()
            .timeout(const Duration(seconds: 5), onTimeout: () => true);
        
        if (!hasPermissions) {
          await _healthDataService.requestHealthPermissions()
              .timeout(const Duration(seconds: 10));
        }

        // Fetch fresh data with timeout
        final freshData = await _healthDataService.getHRVData(daysBack: 30)
            .timeout(const Duration(seconds: 15));
        
        if (freshData.isNotEmpty) {
          _recentData = freshData;
          await _storageService.saveHRVDataPoints(freshData);
          gotRealData = true;
        }
      } catch (e) {
        logger.w('Real health data fetch failed: $e, using mock data');
      }

      // If no real data, generate mock data for demo
      if (!gotRealData && _recentData.isEmpty) {
        logger.i('Generating mock HRV data for demo');
        _recentData = _generateMockData();
        await _storageService.saveHRVDataPoints(_recentData);
      }

      // Run analysis on available data
      if (_recentData.isNotEmpty) {
        try {
          final allData = _storageService.getAllHRVData();
          _latestAnalysis = HRVAnalysisService.analyzeHRV(_recentData, allData);
          await _storageService.saveAnalysis(_latestAnalysis!);
        } catch (e) {
          logger.e('Analysis failed: $e');
        }
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Background initialization error: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Generate mock HRV data for testing
  List<HRVDataPoint> _generateMockData() {
    final random = Random();
    final dataPoints = <HRVDataPoint>[];
    final now = DateTime.now();

    for (int i = 30; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      
      // Generate 2 measurements per day
      for (int j = 0; j < 2; j++) {
        final baseHRV = 60 + random.nextInt(40);
        final hrv = baseHRV + random.nextInt(20) - 10;
        final hr = 65 + random.nextInt(30);

        dataPoints.add(HRVDataPoint(
          timestamp: date.add(Duration(hours: 6 + (j * 12))),
          heartRateVariability: hrv.clamp(20, 200),
          heartRate: hr,
          source: 'Mock Data (Demo)',
        ));
      }
    }

    return dataPoints;
  }

  /// Refresh HRV data from health sources
  Future<void> refresh() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final freshData = await _healthDataService.getHRVData(daysBack: 30);
      if (freshData.isNotEmpty) {
        _recentData = freshData;
        await _storageService.saveHRVDataPoints(freshData);

        // Re-run analysis
        final allData = _storageService.getAllHRVData();
        _latestAnalysis = HRVAnalysisService.analyzeHRV(_recentData, allData);
        await _storageService.saveAnalysis(_latestAnalysis!);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to refresh HRV data: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get HRV data for a specific time period
  List<HRVDataPoint> getDataForPeriod(int days) {
    return _storageService.getHRVDataForLastDays(days);
  }

  /// Clear all stored data
  Future<void> clearAllData() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _storageService.clearAllData();
      _recentData = [];
      _latestAnalysis = null;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to clear data: $e';
      _isLoading = false;
      notifyListeners();
    }
  }
}

/// Mock data service for testing without real HealthKit/Health Connect data
class MockDataService {
  static const int baseHRV = 65;
  static const int variationRange = 30;

  /// Generate realistic mock HRV data for the last N days
  static List<HRVDataPoint> generateMockHRVData({int daysBack = 30}) {
    final random = Random();
    final dataPoints = <HRVDataPoint>[];
    final now = DateTime.now();

    for (int i = daysBack; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      
      // Generate multiple measurements per day (morning, afternoon, evening)
      for (int timeOfDay = 0; timeOfDay < 3; timeOfDay++) {
        // Add realistic variation - HRV tends to be higher in morning
        final timeVariation = timeOfDay == 0 ? 1.2 : 1.0 - (timeOfDay * 0.15);
        
        // Add day-to-day variation
        final dayVariation = 0.8 + random.nextDouble() * 0.4;
        
        // Calculate HRV with variation
        final hrv = (baseHRV * timeVariation * dayVariation).toInt() +
            random.nextInt(variationRange) -
            (variationRange ~/ 2);

        // Calculate heart rate (typically 60-100 bpm)
        final hr = 60 + random.nextInt(40);

        final timestamp = date.add(Duration(hours: 6 + (timeOfDay * 8)));

        dataPoints.add(HRVDataPoint(
          timestamp: timestamp,
          heartRateVariability: max(20, hrv), // Ensure realistic values
          heartRate: hr,
          source: 'Mock Data',
        ));
      }
    }

    return dataPoints;
  }

  /// Generate mock analysis for demo purposes
  static HRVAnalysis generateMockAnalysis(List<HRVDataPoint> dataPoints) {
    final avgHRV = dataPoints.isEmpty
        ? 50.0
        : dataPoints.fold<int>(0, (sum, point) => sum + point.heartRateVariability) /
            dataPoints.length;

    final stdDev = _calculateStdDev(dataPoints);
    final trend = _calculateTrend(dataPoints);
    
    // Determine capacity and capability
    String capacity = 'Moderate';
    if (avgHRV > 70) capacity = 'High';
    if (avgHRV < 45) capacity = 'Low';

    String capability = 'Base';
    if (trend > 5 && capacity == 'High') capability = 'Peak';
    if (trend > 0 && capacity != 'Low') capability = 'Build';
    if (trend < -5) capability = 'Rest';

    return HRVAnalysis(
      averageHRV: avgHRV,
      standardDeviation: stdDev,
      trend: trend,
      capacityLevel: capacity,
      capabilityLevel: capability,
      recommendations: _generateRecommendations(capacity, capability, trend),
      analysisDate: DateTime.now(),
    );
  }

  static double _calculateStdDev(List<HRVDataPoint> data) {
    if (data.isEmpty) return 0;
    final mean = data.fold<int>(0, (sum, point) => sum + point.heartRateVariability) /
        data.length;
    final variance = data.fold<double>(0, (sum, point) {
      final diff = point.heartRateVariability - mean;
      return sum + (diff * diff);
    }) /
        data.length;
    return sqrt(variance);
  }

  static double _calculateTrend(List<HRVDataPoint> data) {
    if (data.length < 14) return 0;
    final sorted = List<HRVDataPoint>.from(data)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    
    final recentData = sorted.skip(max(0, sorted.length - 14)).toList();
    final splitPoint = recentData.length ~/ 2;
    
    final firstWeek = recentData.sublist(0, splitPoint);
    final secondWeek = recentData.sublist(splitPoint);
    
    final firstAvg = firstWeek.isEmpty
        ? 0.0
        : firstWeek.fold<int>(0, (sum, point) => sum + point.heartRateVariability) /
            firstWeek.length;
    final secondAvg = secondWeek.isEmpty
        ? 0.0
        : secondWeek.fold<int>(0, (sum, point) => sum + point.heartRateVariability) /
            secondWeek.length;
    
    if (firstAvg == 0) return 0;
    return ((secondAvg - firstAvg) / firstAvg) * 100;
  }

  static List<String> _generateRecommendations(
      String capacity, String capability, double trend) {
    return [
      'Your HRV is in the $capacity range.',
      'Current training capability: $capability',
      trend > 0
          ? 'Your HRV is trending upward - recovery is improving!'
          : 'Your HRV is trending downward - focus on recovery.',
      'Maintain 7-9 hours of quality sleep daily.',
      'Consider adding relaxation or meditation techniques.',
      'Monitor your HRV daily for best insights.',
    ];
  }
}