import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/analytics.dart';
import '../../providers/analytics_provider.dart';

/// Widget for filtering analytics by time period
class AnalyticsPeriodFilter extends StatelessWidget {
  const AnalyticsPeriodFilter({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AnalyticsProvider>(
      builder: (context, provider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Time Period',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: AnalyticsPeriod.values.map((period) {
                  final isSelected = provider.selectedPeriod == period;
                  final isFirst = period == AnalyticsPeriod.values.first;
                  final isLast = period == AnalyticsPeriod.values.last;
                  
                  return Expanded(
                    child: GestureDetector(
                      onTap: provider.isDashboardLoading
                          ? null
                          : () => provider.setSelectedPeriod(period),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.only(
                            topLeft: isFirst ? const Radius.circular(12) : Radius.zero,
                            bottomLeft: isFirst ? const Radius.circular(12) : Radius.zero,
                            topRight: isLast ? const Radius.circular(12) : Radius.zero,
                            bottomRight: isLast ? const Radius.circular(12) : Radius.zero,
                          ),
                        ),
                        child: Text(
                          period.displayName,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            
            // Loading indicator
            if (provider.isDashboardLoading)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Loading analytics...',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}