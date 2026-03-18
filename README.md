# HRV Analysis App

A cross-platform Flutter application for retrieving and analyzing Heart Rate Variability (HRV) data from Apple Health (HealthKit) and Android Health Connect.

## Features

- **Real-time HRV Data Retrieval**: Seamlessly connects to iOS HealthKit and Android Health Connect
- **Advanced Analysis**: Calculates HRV metrics including averages, trends, and standard deviations
- **Capacity Assessment**: Determines current recovery capacity (Low, Moderate, High)
- **Capability Recommendations**: Suggests optimal training levels based on HRV trends
- **Personalized Insights**: Generates actionable recommendations for training and recovery
- **Data Visualization**: Interactive charts showing HRV trends over time
- **Local Storage**: Privacy-first approach with on-device data persistence using Hive
- **Cross-Platform**: Native support for iPhone and Android devices

## Architecture

### Key Components

- **HRVDataService**: Handles platform-specific health data retrieval
- **HRVAnalysisService**: Pure Dart implementation of HRV analysis algorithms
- **LocalStorageService**: Manages persistent data storage with Hive
- **HRVProvider**: State management using Provider package
- **UI Widgets**: Material Design components for displaying data and recommendations

### Data Flow

```
HealthKit/Health Connect → HRVDataService → LocalStorageService
                                            ↓
                                     HRVAnalysisService
                                            ↓
                                       HRVProvider
                                            ↓
                                        UI Widgets
```

## Getting Started

### Prerequisites

- Flutter SDK (3.0+)
- Xcode for iOS development
- Android Studio for Android development

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd hrv_analysis_app
```

2. Install dependencies:
```bash
flutter pub get
```

3. Configure iOS settings:
   - Open `ios/Runner.xcworkspace` in Xcode
   - Verify HealthKit capability is enabled
   - Check Info.plist permissions

4. Configure Android settings:
   - Verify Health Connect permissions in AndroidManifest.xml
   - Ensure compileSdkVersion is 34+

### Running the App

**iOS:**
```bash
flutter run -d ios
```

**Android:**
```bash
flutter run -d android
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── hrv_models.dart       # HRV data models
├── services/
│   ├── health_data_service.dart      # Platform health data integration
│   ├── hrv_analysis_service.dart     # HRV analysis algorithms
│   └── local_storage_service.dart    # Local data persistence
├── providers/
│   └── hrv_provider.dart     # State management
├── screens/
│   └── home_screen.dart      # Main app screen
└── widgets/
    ├── analysis_card_widget.dart     # Analysis summary display
    ├── hrv_chart_widget.dart         # HRV trend visualization
    ├── loading_widget.dart           # Loading indicator
    ├── recommendations_widget.dart   # Personalized recommendations
    └── ...
```

## HRV Analysis Metrics

### Capacity Levels
- **High**: HRV at or above 75% of baseline
- **Moderate**: HRV between 50-75% of baseline
- **Low**: HRV below 50% of baseline

### Capability Levels (Training Recommendations)
- **Peak**: Ready for high-intensity training
- **Build**: Suitable for moderate-intensity progressive training
- **Base**: Foundational fitness and moderate-intensity work
- **Rest**: Priority on recovery and light activity only

### Key Calculations
- **Average HRV**: Mean of all HRV values over the period
- **Standard Deviation**: Measure of HRV variability
- **Trend**: 7-day moving average comparison (percentage change)

## Permissions

### iOS
The app requires the following HealthKit permissions:
- Read Heart Rate Variability data
- Read Heart Rate data (for context)

### Android
The app requires Health Connect permissions:
- `android.permission.health.READ_HEART_RATE_VARIABILITY`
- `android.permission.health.READ_HEART_RATE`

Users will be prompted to grant these permissions on first use.

## Dependencies

- **flutter**: UI framework
- **health** (^9.0.0): HealthKit/Health Connect integration
- **provider** (^6.1.0): State management
- **hive** & **hive_flutter** (^2.2.3, ^1.2.0): Local data storage
- **fl_chart** (^0.65.0): Data visualization
- **logger** (^2.0.0): Logging utility

## Privacy & Security

- All HRV data is stored locally on the device
- No data is transmitted to external servers
- Users have complete control over their health data
- Follows platform privacy guidelines for HealthKit and Health Connect

## Testing

Run tests with:
```bash
flutter test
```

## Build for Production

**iOS:**
```bash
flutter build ios --release
```

**Android:**
```bash
flutter build appbundle --release
```

## Contributing

Contributions are welcome! Please ensure:
- Code follows Flutter style guidelines
- Complex algorithms are well-commented
- All tests pass before submitting PRs

## License

This project is licensed under the MIT License - see LICENSE file for details.

## Support

For issues, questions, or suggestions, please open an issue on the repository.

## Disclaimer

This app is for informational purposes only and should not be used as medical advice. Always consult with a healthcare professional regarding your health and training decisions.
