import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';
import '../models/hrv_models.dart';

/// Service for local storage of HRV data using Hive
class LocalStorageService {
  static const String hrvDataBoxName = 'hrv_data';
  static const String analysisHistoryBoxName = 'analysis_history';
  static const String appPreferencesBoxName = 'app_preferences';

  final logger = Logger();
  late Box<Map> hrvDataBox;
  late Box<Map> analysisHistoryBox;
  late Box<dynamic> preferencesBox;

  /// Initialize Hive and open all boxes
  Future<void> initialize() async {
    try {
      await Hive.initFlutter();
      
      hrvDataBox = await Hive.openBox<Map>(hrvDataBoxName);
      analysisHistoryBox = await Hive.openBox<Map>(analysisHistoryBoxName);
      preferencesBox = await Hive.openBox(appPreferencesBoxName);
      
      logger.i('Local storage initialized');
    } catch (e) {
      logger.e('Error initializing local storage: $e');
      rethrow;
    }
  }

  /// Save HRV data point
  Future<void> saveHRVDataPoint(HRVDataPoint dataPoint) async {
    try {
      final key = dataPoint.timestamp.toIso8601String();
      await hrvDataBox.put(key, {
        'timestamp': dataPoint.timestamp.toIso8601String(),
        'hrv': dataPoint.heartRateVariability,
        'heartRate': dataPoint.heartRate,
        'source': dataPoint.source ?? 'Unknown',
      });
    } catch (e) {
      logger.e('Error saving HRV data point: $e');
      rethrow;
    }
  }

  /// Save multiple HRV data points
  Future<void> saveHRVDataPoints(List<HRVDataPoint> dataPoints) async {
    try {
      final batch = <String, Map>{};
      for (final point in dataPoints) {
        final key = point.timestamp.toIso8601String();
        batch[key] = {
          'timestamp': point.timestamp.toIso8601String(),
          'hrv': point.heartRateVariability,
          'heartRate': point.heartRate,
          'source': point.source ?? 'Unknown',
        };
      }
      await hrvDataBox.putAll(batch);
      logger.i('Saved ${batch.length} HRV data points');
    } catch (e) {
      logger.e('Error saving HRV data points: $e');
      rethrow;
    }
  }

  /// Get all stored HRV data
  List<HRVDataPoint> getAllHRVData() {
    try {
      final dataPoints = <HRVDataPoint>[];
      for (final value in hrvDataBox.values) {
        final map = value as Map;
        dataPoints.add(HRVDataPoint(
          timestamp: DateTime.parse(map['timestamp'] as String),
          heartRateVariability: map['hrv'] as int,
          heartRate: map['heartRate'] as int,
          source: map['source'] as String?,
        ));
      }
      return dataPoints;
    } catch (e) {
      logger.e('Error retrieving HRV data: $e');
      return [];
    }
  }

  /// Get HRV data for last N days
  List<HRVDataPoint> getHRVDataForLastDays(int days) {
    try {
      final cutoffDate = DateTime.now().subtract(Duration(days: days));
      final dataPoints = <HRVDataPoint>[];

      for (final value in hrvDataBox.values) {
        final map = value as Map;
        final timestamp = DateTime.parse(map['timestamp'] as String);

        if (timestamp.isAfter(cutoffDate)) {
          dataPoints.add(HRVDataPoint(
            timestamp: timestamp,
            heartRateVariability: map['hrv'] as int,
            heartRate: map['heartRate'] as int,
            source: map['source'] as String?,
          ));
        }
      }

      dataPoints.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      return dataPoints;
    } catch (e) {
      logger.e('Error retrieving HRV data for last $days days: $e');
      return [];
    }
  }

  /// Save analysis result
  Future<void> saveAnalysis(HRVAnalysis analysis) async {
    try {
      final key = analysis.analysisDate.toIso8601String();
      await analysisHistoryBox.put(key, {
        'date': analysis.analysisDate.toIso8601String(),
        'averageHRV': analysis.averageHRV,
        'standardDeviation': analysis.standardDeviation,
        'trend': analysis.trend,
        'capacityLevel': analysis.capacityLevel,
        'capabilityLevel': analysis.capabilityLevel,
        'recommendations': analysis.recommendations,
      });
    } catch (e) {
      logger.e('Error saving analysis: $e');
      rethrow;
    }
  }

  /// Get latest analysis
  HRVAnalysis? getLatestAnalysis() {
    try {
      if (analysisHistoryBox.isEmpty) return null;

      final latest = analysisHistoryBox.values.last as Map;
      return HRVAnalysis(
        averageHRV: latest['averageHRV'] as double,
        standardDeviation: latest['standardDeviation'] as double,
        trend: latest['trend'] as double,
        capacityLevel: latest['capacityLevel'] as String,
        capabilityLevel: latest['capabilityLevel'] as String,
        recommendations: List<String>.from(latest['recommendations'] as List),
        analysisDate: DateTime.parse(latest['date'] as String),
      );
    } catch (e) {
      logger.e('Error retrieving latest analysis: $e');
      return null;
    }
  }

  /// Clear all data
  Future<void> clearAllData() async {
    try {
      await hrvDataBox.clear();
      await analysisHistoryBox.clear();
      logger.i('All data cleared');
    } catch (e) {
      logger.e('Error clearing data: $e');
      rethrow;
    }
  }
}
