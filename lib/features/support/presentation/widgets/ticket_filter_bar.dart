import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../providers/support_ticket_provider.dart';
import '../../data/models/support_ticket.dart';

/// Widget for filtering support tickets
class TicketFilterBar extends StatelessWidget {
  final SupportTicketProvider provider;

  const TicketFilterBar({
    super.key,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    // Don't show filters if searching
    if (provider.searchQuery != null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(
          bottom: BorderSide(
            color: AppColors.lightGrey,
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Priority filter
          if (_shouldShowFilters()) ...[
            Text(
              'Filter by Priority',
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.primaryText,
              ),
            ),
            const SizedBox(height: AppConstants.smallPadding),
            _buildPriorityFilters(),
            
            const SizedBox(height: AppConstants.defaultPadding),
            
            // Category filter
            Text(
              'Filter by Category',
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.primaryText,
              ),
            ),
            const SizedBox(height: AppConstants.smallPadding),
            _buildCategoryFilters(),
            
            // Clear filters button
            if (_hasActiveFilters()) ...[
              const SizedBox(height: AppConstants.defaultPadding),
              TextButton.icon(
                onPressed: provider.clearFilters,
                icon: const Icon(Icons.clear),
                label: const Text('Clear Filters'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryPink,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildPriorityFilters() {
    return Wrap(
      spacing: AppConstants.smallPadding,
      runSpacing: AppConstants.smallPadding,
      children: provider.availablePriorities.map((priority) {
        final isSelected = provider.priorityFilter == priority;
        
        return FilterChip(
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _getPriorityColor(priority),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text(priority.displayName),
            ],
          ),
          selected: isSelected,
          onSelected: (selected) {
            provider.setPriorityFilter(selected ? priority : null);
          },
          backgroundColor: AppColors.lightGrey,
          selectedColor: AppColors.primaryPink.withValues(alpha:0.2),
          checkmarkColor: AppColors.primaryPink,
          labelStyle: AppTextStyles.bodySmall.copyWith(
            color: isSelected ? AppColors.primaryPink : AppColors.secondaryText,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCategoryFilters() {
    return Wrap(
      spacing: AppConstants.smallPadding,
      runSpacing: AppConstants.smallPadding,
      children: provider.availableCategories.map((category) {
        final isSelected = provider.categoryFilter == category;
        
        return FilterChip(
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                category.icon,
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(width: 4),
              Text(category.displayName),
            ],
          ),
          selected: isSelected,
          onSelected: (selected) {
            provider.setCategoryFilter(selected ? category : null);
          },
          backgroundColor: AppColors.lightGrey,
          selectedColor: AppColors.primaryPink.withValues(alpha:0.2),
          checkmarkColor: AppColors.primaryPink,
          labelStyle: AppTextStyles.bodySmall.copyWith(
            color: isSelected ? AppColors.primaryPink : AppColors.secondaryText,
          ),
        );
      }).toList(),
    );
  }

  bool _shouldShowFilters() {
    // Show filters if we have tickets and not searching
    return provider.tickets.isNotEmpty && provider.searchQuery == null;
  }

  bool _hasActiveFilters() {
    return provider.priorityFilter != null || 
           provider.categoryFilter != null;
  }

  Color _getPriorityColor(TicketPriority priority) {
    switch (priority) {
      case TicketPriority.low:
        return AppColors.success;
      case TicketPriority.medium:
        return AppColors.warning;
      case TicketPriority.high:
        return const Color(0xFFFF8C00); // Dark orange
      case TicketPriority.urgent:
        return AppColors.error;
    }
  }
}