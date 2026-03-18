# HRV Analysis App - Copilot Instructions

## Project Overview
Cross-platform Flutter app for retrieving and analyzing Heart Rate Variability (HRV) data from:
- **iOS**: HealthKit framework
- **Android**: Health Connect API

Features:
- Real-time HRV data retrieval
- Local data analysis and trend tracking
- Capacity and capability recommendations based on HRV metrics
- Privacy-first approach with on-device processing

## Development Guidelines

### Architecture
- **State Management**: Provider or Riverpod for clean state management
- **Health Data**: health or health_plus package for platform integration
- **Analysis Engine**: Pure Dart implementation for HRV metrics calculation
- **Database**: Hive or SQLite for local storage

### Key Packages
- `flutter`: Core framework
- `health` or `health_plus`: HealthKit/Health Connect integration
- `provider` or `riverpod`: State management
- `hive` or `sqflite`: Local persistence
- `fl_chart`: Data visualization

### Code Style
- Follow Flutter style guide
- Use meaningful variable and function names
- Comment complex analysis algorithms
- Keep business logic separate from UI

### Important Notes
- Always test on both iOS (HealthKit) and Android (Health Connect)
- Ensure proper permissions are requested and handled
- Store HRV data locally to respect user privacy
- Test analysis algorithms with realistic HRV data ranges
