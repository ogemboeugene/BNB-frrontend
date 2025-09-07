import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/bill_provider.dart';
import '../../data/models/bill.dart';

/// Widget for filtering bills by status and type
class BillFilters extends StatelessWidget {
  const BillFilters({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BillProvider>(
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
                  ...BillStatus.values.map((status) {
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
            
            // Type Filters
            const Text(
              'Type',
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
                  _buildTypeChip(
                    context,
                    'All',
                    null,
                    provider.typeFilter == null,
                    () => provider.filterByType(null),
                  ),
                  const SizedBox(width: 8),
                  ...BillType.values.map((type) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildTypeChip(
                        context,
                        type.displayName,
                        type,
                        provider.typeFilter == type,
                        () => provider.filterByType(type),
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
    BillStatus? status,
    bool isSelected,
    VoidCallback onTap,
  ) {
    Color chipColor = AppColors.textSecondary;
    if (status != null) {
      switch (status) {
        case BillStatus.pending:
          chipColor = AppColors.warning;
          break;
        case BillStatus.paid:
          chipColor = AppColors.success;
          break;
        case BillStatus.overdue:
          chipColor = AppColors.error;
          break;
        case BillStatus.cancelled:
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

  Widget _buildTypeChip(
    BuildContext context,
    String label,
    BillType? type,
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
}
