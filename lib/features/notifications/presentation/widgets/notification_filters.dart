import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/notification_provider.dart';
import '../../data/models/notification_models.dart';

/// Widget for filtering notifications by read status and type
class NotificationFilters extends StatelessWidget {
  const NotificationFilters({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationProvider>(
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
            
            // Read Status Filters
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
                  _buildReadStatusChip(
                    context,
                    'All',
                    null,
                    provider.readFilter == null,
                    () => provider.filterByReadStatus(null),
                  ),
                  const SizedBox(width: 8),
                  _buildReadStatusChip(
                    context,
                    'Unread',
                    false,
                    provider.readFilter == false,
                    () => provider.filterByReadStatus(false),
                  ),
                  const SizedBox(width: 8),
                  _buildReadStatusChip(
                    context,
                    'Read',
                    true,
                    provider.readFilter == true,
                    () => provider.filterByReadStatus(true),
                  ),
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
                  ...NotificationType.values.map((type) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildTypeChip(
                        context,
                        type.displayName,
                        type,
                        provider.typeFilter == type,
                        () => provider.filterByType(type == provider.typeFilter ? null : type),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildReadStatusChip(
    BuildContext context,
    String label,
    bool? isRead,
    bool isSelected,
    VoidCallback onTap,
  ) {
    Color chipColor = AppColors.primary;
    if (isRead == false) {
      chipColor = AppColors.warning;
    } else if (isRead == true) {
      chipColor = AppColors.success;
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
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isRead != null)
              Icon(
                isRead ? Icons.mark_email_read : Icons.mark_email_unread,
                size: 14,
                color: isSelected ? Colors.white : chipColor,
              ),
            if (isRead != null) const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : chipColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeChip(
    BuildContext context,
    String label,
    NotificationType? type,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected 
              ? AppColors.secondary 
              : AppColors.secondary.withValues(alpha:0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.secondary.withValues(alpha:0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (type != null)
              Icon(
                _getTypeIcon(type),
                size: 14,
                color: isSelected ? Colors.white : AppColors.secondary,
              ),
            if (type != null) const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : AppColors.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getTypeIcon(NotificationType type) {
    switch (type) {
      case NotificationType.booking:
        return Icons.calendar_month;
      case NotificationType.payment:
        return Icons.payment;
      case NotificationType.complaint:
        return Icons.support_agent;
      case NotificationType.message:
        return Icons.message;
      case NotificationType.system:
        return Icons.settings;
      case NotificationType.promotion:
        return Icons.campaign;
      case NotificationType.reminder:
        return Icons.notifications;
    }
  }
}
