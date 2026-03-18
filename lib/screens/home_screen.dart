import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/hrv_provider.dart';
import '../widgets/hrv_chart_widget.dart';
import '../widgets/analysis_card_widget.dart';
import '../widgets/recommendations_widget.dart';
import '../widgets/loading_widget.dart';

/// Home screen displaying HRV data, analysis, and recommendations
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize and load data when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HRVProvider>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('HRV Analysis'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<HRVProvider>().refresh(),
            tooltip: 'Refresh data',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // TODO: Navigate to settings
            },
            tooltip: 'Settings',
          ),
        ],
      ),
      body: Consumer<HRVProvider>(
        builder: (context, hrvProvider, _) {
          if (hrvProvider.isLoading && !hrvProvider.hasData) {
            return const LoadingWidget();
          }

          if (hrvProvider.errorMessage != null) {
            return ErrorWidget(message: hrvProvider.errorMessage!);
          }

          if (!hrvProvider.hasData) {
            return const NoDataWidget();
          }

          return RefreshIndicator(
            onRefresh: () => hrvProvider.refresh(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Analysis Summary Cards
                  if (hrvProvider.latestAnalysis != null)
                    AnalysisCardWidget(analysis: hrvProvider.latestAnalysis!),
                  
                  const SizedBox(height: 24),
                  
                  // HRV Trend Chart
                  const Text(
                    'HRV Trend (Last 7 Days)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  HRVChartWidget(dataPoints: hrvProvider.recentData),
                  
                  const SizedBox(height: 24),
                  
                  // Recommendations
                  if (hrvProvider.latestAnalysis != null) ...[
                    const Text(
                      'Recommendations',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    RecommendationsWidget(
                      recommendations: hrvProvider.latestAnalysis!.recommendations,
                    ),
                  ],
                  
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Widget displayed when an error occurs
class ErrorWidget extends StatelessWidget {
  final String message;

  const ErrorWidget({Key? key, required this.message}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Error Loading Data',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.read<HRVProvider>().initialize(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget displayed when no data is available
class NoDataWidget extends StatelessWidget {
  const NoDataWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_outline,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'No HRV Data Available',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Grant Health permissions to retrieve your HRV data.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.read<HRVProvider>().initialize(),
              icon: const Icon(Icons.health_and_safety),
              label: const Text('Grant Permissions'),
            ),
          ],
        ),
      ),
    );
  }
}
