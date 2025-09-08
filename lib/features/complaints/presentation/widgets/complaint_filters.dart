import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/complaint_provider.dart';
import '../../data/models/complaint_models.dart';

/// Widget for filtering complaints by status, category, and priority
class ComplaintFilters extends StatelessWidget {
  const ComplaintFilters({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ComplaintProvider>(
      builder: (context, provider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filters',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            
            // Status Filters
            const Text(
              'Status',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildStatusChip(
                    context,
                    'All',
                    null,
                    provider.statusFilter == null,
                    () => provider.filterByStatus(null),
                  ),
                  const SizedBox(width: 8),
                  ...ComplaintStatus.values.map((status) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildStatusChip(
                        context,
                        status.displayName,
                        status,
                        provider.statusFilter == status,
                        () => provider.filterByStatus(status),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Category Filters
            const Text(
              'Category',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildCategoryChip(
                    context,
                    'All',
                    null,
                    provider.categoryFilter == null,
                    () => provider.filterByCategory(null),
                  ),
                  const SizedBox(width: 8),
                  ...ComplaintCategory.values.map((category) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildCategoryChip(
                        context,
                        category.displayName,
                        category,
                        provider.categoryFilter == category,
                        () => provider.filterByCategory(category),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Priority Filters
            const Text(
              'Priority',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildPriorityChip(
                    context,
                    'All',
                    null,
                    provider.priorityFilter == null,
                    () => provider.filterByPriority(null),
                  ),
                  const SizedBox(width: 8),
                  ...ComplaintPriority.values.map((priority) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildPriorityChip(
                        context,
                        priority.displayName,
                        priority,
                        provider.priorityFilter == priority,
                        () => provider.filterByPriority(priority),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  Widget _buildStatusChip(
    BuildContext context,
    String label,
    ComplaintStatus? status,
    bool isSelected,
    VoidCallback onTap,
  ) {
    Color chipColor = AppColors.textSecondary;
    if (status != null) {
      switch (status) {
        case ComplaintStatus.pending:
          chipColor = AppColors.warning;
          break;
        case ComplaintStatus.open:
          chipColor = AppColors.warning;
          break;
        case ComplaintStatus.inProgress:
          chipColor = AppColors.info;
          break;
        case ComplaintStatus.resolved:
          chipColor = AppColors.success;
          break;
        case ComplaintStatus.rejected:
          chipColor = AppColors.error;
          break;
        case ComplaintStatus.cancelled:
          chipColor = AppColors.textSecondary;
          break;
      }
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? chipColor : chipColor.withValues(alpha:0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: chipColor.withValues(alpha:0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : chipColor,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(
    BuildContext context,
    String label,
    ComplaintCategory? category,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected 
              ? AppColors.primary 
              : AppColors.primary.withValues(alpha:0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primary.withValues(alpha:0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityChip(
    BuildContext context,
    String label,
    ComplaintPriority? priority,
    bool isSelected,
    VoidCallback onTap,
  ) {
    Color chipColor = AppColors.textSecondary;
    if (priority != null) {
      switch (priority) {
        case ComplaintPriority.low:
          chipColor = AppColors.success;
          break;
        case ComplaintPriority.medium:
          chipColor = AppColors.warning;
          break;
        case ComplaintPriority.high:
          chipColor = AppColors.error;
          break;
        case ComplaintPriority.urgent:
          chipColor = AppColors.error;
          break;
      }
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? chipColor : chipColor.withValues(alpha:0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: chipColor.withValues(alpha:0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : chipColor,
          ),
        ),
      ),
    );
  }
}
