import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/analytics.dart';

/// Widget displaying analytics metrics in a grid layout
class AnalyticsMetricsGrid extends StatelessWidget {
  final DashboardAnalytics analytics;
  final AnalyticsPeriod period;

  const AnalyticsMetricsGrid({
    super.key,
    required this.analytics,
    required this.period,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Key Metrics',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        
        // First row - Views and Bookings
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'Views',
                value: analytics.totalViews.toString(),
                subtitle: period.displayName,
                icon: Icons.visibility,
                color: AppColors.info,
                trend: _calculateViewsTrend(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                title: 'Bookings',
                value: analytics.totalBookings.toString(),
                subtitle: period.displayName,
                icon: Icons.calendar_month,
                color: AppColors.success,
                trend: _calculateBookingsTrend(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        // Second row - Revenue and Rating
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'Revenue',
                value: '\$${_formatMoney(analytics.totalRevenue)}',
                subtitle: period.displayName,
                icon: Icons.attach_money,
                color: AppColors.primaryPink,
                trend: _calculateRevenueTrend(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                title: 'Avg Rating',
                value: analytics.averageRating.toStringAsFixed(1),
                subtitle: 'out of 5.0',
                icon: Icons.star,
                color: AppColors.warning,
                showRating: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        // Third row - Conversion Rate and Properties
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                title: 'Conversion',
                value: '${_calculateConversionRate().toStringAsFixed(1)}%',
                subtitle: 'Views to Bookings',
                icon: Icons.trending_up,
                color: AppColors.primaryPurple,
                trend: MetricTrend.neutral,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                title: 'Properties',
                value: analytics.totalProperties.toString(),
                subtitle: 'Active Listings',
                icon: Icons.home,
                color: AppColors.primary,
                trend: MetricTrend.neutral,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    MetricTrend trend = MetricTrend.neutral,
    bool showRating = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with icon and trend
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha:0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 20,
                ),
              ),
              const Spacer(),
              if (trend != MetricTrend.neutral) _buildTrendIndicator(trend),
            ],
          ),
          const SizedBox(height: 12),
          
          // Title
          Text(
            title,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          
          // Value with rating stars if applicable
          Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (showRating) _buildRatingStars(analytics.averageRating),
            ],
          ),
          const SizedBox(height: 4),
          
          // Subtitle
          Text(
            subtitle,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendIndicator(MetricTrend trend) {
    IconData icon;
    Color color;
    
    switch (trend) {
      case MetricTrend.up:
        icon = Icons.trending_up;
        color = AppColors.success;
        break;
      case MetricTrend.down:
        icon = Icons.trending_down;
        color = AppColors.error;
        break;
      case MetricTrend.neutral:
        icon = Icons.trending_flat;
        color = AppColors.textSecondary;
        break;
    }
    
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Icon(
        icon,
        color: color,
        size: 16,
      ),
    );
  }

  Widget _buildRatingStars(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating.floor()
              ? Icons.star
              : index < rating
                  ? Icons.star_half
                  : Icons.star_border,
          color: AppColors.warning,
          size: 14,
        );
      }),
    );
  }

  String _formatMoney(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      return amount.toStringAsFixed(0);
    }
  }

  double _calculateConversionRate() {
    if (analytics.totalViews == 0) return 0.0;
    return (analytics.totalBookings / analytics.totalViews) * 100;
  }

  // Mock trend calculations - in a real app, these would compare with previous periods
  MetricTrend _calculateViewsTrend() {
    // Mock logic - in reality, you'd compare with previous period data
    final conversionRate = _calculateConversionRate();
    if (conversionRate > 10) return MetricTrend.up;
    if (conversionRate < 5) return MetricTrend.down;
    return MetricTrend.neutral;
  }

  MetricTrend _calculateBookingsTrend() {
    // Mock logic
    if (analytics.totalBookings > 10) return MetricTrend.up;
    if (analytics.totalBookings < 5) return MetricTrend.down;
    return MetricTrend.neutral;
  }

  MetricTrend _calculateRevenueTrend() {
    // Mock logic
    if (analytics.totalRevenue > 1500) return MetricTrend.up;
    if (analytics.totalRevenue < 500) return MetricTrend.down;
    return MetricTrend.neutral;
  }
}

/// Enum for representing metric trends
enum MetricTrend {
  up,
  down,
  neutral,
}