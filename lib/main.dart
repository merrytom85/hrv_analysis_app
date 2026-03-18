import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/health_data_service.dart';
import 'services/local_storage_service.dart';
import 'providers/hrv_provider.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize local storage
  final storageService = LocalStorageService();
  await storageService.initialize();
  
  runApp(
    MultiProvider(
      providers: [
        Provider<HealthDataService>(create: (_) => HealthDataService()),
        Provider<LocalStorageService>(create: (_) => storageService),
        ChangeNotifierProvider(
          create: (_) => HRVProvider(
            healthDataService: HealthDataService(),
            storageService: storageService,
          ),
        ),
      ],
      child: const HRVAnalysisApp(),
    ),
  );
}

class HRVAnalysisApp extends StatelessWidget {
  const HRVAnalysisApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HRV Analysis',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
