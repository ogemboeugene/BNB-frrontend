import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/calendar.dart';
import '../../providers/calendar_provider.dart';

/// Widget for filtering calendar view options
class CalendarFilters extends StatelessWidget {
  const CalendarFilters({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CalendarProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Filter Options',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              
              // Filter chips
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildFilterChip(
                    context,
                    label: 'Available Only',
                    isSelected: provider.filter.showAvailableOnly == true,
                    onTap: () => _toggleAvailableOnly(provider),
                  ),
                  _buildFilterChip(
                    context,
                    label: 'Blocked Only',
                    isSelected: provider.filter.showBlockedOnly == true,
                    onTap: () => _toggleBlockedOnly(provider),
                  ),
                  _buildFilterChip(
                    context,
                    label: 'Price Overrides',
                    isSelected: provider.filter.showWithPriceOverrides == true,
                    onTap: () => _togglePriceOverrides(provider),
                  ),
                  if (provider.filter.hasActiveFilters)
                    _buildFilterChip(
                      context,
                      label: 'Clear All',
                      isSelected: false,
                      onTap: () => _clearFilters(provider),
                      isAction: true,
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    bool isAction = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : isAction
                  ? AppColors.error.withValues(alpha:0.1)
                  : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : isAction
                    ? AppColors.error
                    : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? Colors.white
                : isAction
                    ? AppColors.error
                    : AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  void _toggleAvailableOnly(CalendarProvider provider) {
    final newValue = provider.filter.showAvailableOnly != true;
    provider.updateFilter(provider.filter.copyWith(
      showAvailableOnly: newValue,
      showBlockedOnly: newValue ? false : provider.filter.showBlockedOnly,
    ));
  }

  void _toggleBlockedOnly(CalendarProvider provider) {
    final newValue = provider.filter.showBlockedOnly != true;
    provider.updateFilter(provider.filter.copyWith(
      showBlockedOnly: newValue,
      showAvailableOnly: newValue ? false : provider.filter.showAvailableOnly,
    ));
  }

  void _togglePriceOverrides(CalendarProvider provider) {
    final newValue = provider.filter.showWithPriceOverrides != true;
    provider.updateFilter(provider.filter.copyWith(
      showWithPriceOverrides: newValue,
    ));
  }

  void _clearFilters(CalendarProvider provider) {
    provider.updateFilter(const CalendarFilter());
  }
}