import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/gradient_app_bar.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../core/widgets/error_display.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../providers/analytics_provider.dart';
import '../widgets/analytics_summary_card.dart';
import '../widgets/analytics_period_filter.dart';
import '../widgets/analytics_chart_section.dart';
import '../widgets/analytics_metrics_grid.dart';
import '../widgets/analytics_export_button.dart';

/// Analytics dashboard screen showing comprehensive performance metrics
class AnalyticsDashboardScreen extends StatefulWidget {
  const AnalyticsDashboardScreen({super.key});

  @override
  State<AnalyticsDashboardScreen> createState() => _AnalyticsDashboardScreenState();
}

class _AnalyticsDashboardScreenState extends State<AnalyticsDashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadInitialData();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _fadeController.forward();
    _slideController.forward();
  }

  Future<void> _loadInitialData() async {
    final provider = context.read<AnalyticsProvider>();
    await provider.loadDashboardAnalytics();
  }

  Future<void> _onRefresh() async {
    final provider = context.read<AnalyticsProvider>();
    await provider.refreshAll();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'Analytics Dashboard',
        actions: [
          const AnalyticsExportButton(),
          IconButton(
            onPressed: _onRefresh,
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: Consumer<AnalyticsProvider>(
        builder: (context, provider, child) {
          return LoadingOverlay(
            isLoading: provider.isDashboardLoading && 
                      provider.dashboardAnalytics == null,
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              color: AppColors.primary,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: _buildContent(provider),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(AnalyticsProvider provider) {
    if (provider.dashboardError != null && provider.dashboardAnalytics == null) {
      return ErrorDisplay(
        message: provider.dashboardError!,
        onRetry: _loadInitialData,
      );
    }

    if (provider.dashboardAnalytics == null && !provider.isDashboardLoading) {
      return const EmptyState(
        message: 'No analytics data available. Analytics will appear here once you have some activity.',
        icon: Icons.analytics_outlined,
      );
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Period Filter
          const Padding(
            padding: EdgeInsets.all(20),
            child: AnalyticsPeriodFilter(),
          ),

          // Summary Cards
          if (provider.dashboardAnalytics != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AnalyticsSummaryCard(
                analytics: provider.dashboardAnalytics!,
              ),
            ),

          const SizedBox(height: 20),

          // Metrics Grid
          if (provider.dashboardAnalytics != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AnalyticsMetricsGrid(
                analytics: provider.dashboardAnalytics!,
                period: provider.selectedPeriod,
              ),
            ),

          const SizedBox(height: 20),

          // Charts Section
          if (provider.dashboardAnalytics != null)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: AnalyticsChartSection(),
            ),

          const SizedBox(height: 20),

          // Error Message for partial load failures
          if (provider.dashboardError != null && provider.dashboardAnalytics != null)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha:0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.warning.withValues(alpha:0.2)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.warning,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Some data may be incomplete: ${provider.dashboardError}',
                        style: TextStyle(
                          color: AppColors.warning.withValues(alpha:0.8),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Bottom padding
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}