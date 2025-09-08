import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/complaint_models.dart';

/// Widget displaying individual complaint item in the list
class ComplaintListItem extends StatelessWidget {
  final Complaint complaint;
  final Function(Complaint) onTap;

  const ComplaintListItem({
    super.key,
    required this.complaint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onTap(complaint),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _getBorderColor(),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha:0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            complaint.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                complaint.formattedId,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '•',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary.withValues(alpha:0.5),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                complaint.category.displayName,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _buildStatusChip(),
                        const SizedBox(height: 4),
                        _buildPriorityChip(),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Description
                Text(
                  complaint.description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),

                // Footer Row
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: AppColors.textSecondary.withValues(alpha:0.7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatDate(complaint.createdAt),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary.withValues(alpha:0.7),
                      ),
                    ),
                    if (complaint.attachments.isNotEmpty) ...[
                      const SizedBox(width: 12),
                      Icon(
                        Icons.attachment,
                        size: 14,
                        color: AppColors.textSecondary.withValues(alpha:0.7),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${complaint.attachments.length}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary.withValues(alpha:0.7),
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (complaint.isResolved && complaint.resolvedAt != null)
                      Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            size: 14,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Resolved ${_formatDate(complaint.resolvedAt!)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.success,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip() {
    Color color;
    IconData icon;

    switch (complaint.status) {
      case ComplaintStatus.pending:
        color = AppColors.warning;
        icon = Icons.pending;
        break;
      case ComplaintStatus.open:
        color = AppColors.warning;
        icon = Icons.report_problem;
        break;
      case ComplaintStatus.inProgress:
        color = AppColors.info;
        icon = Icons.hourglass_empty;
        break;
      case ComplaintStatus.resolved:
        color = AppColors.success;
        icon = Icons.check_circle;
        break;
      case ComplaintStatus.rejected:
        color = AppColors.error;
        icon = Icons.cancel;
        break;
      case ComplaintStatus.cancelled:
        color = AppColors.textSecondary;
        icon = Icons.close;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            complaint.status.displayName,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityChip() {
    Color color;
    IconData icon;

    switch (complaint.priority) {
      case ComplaintPriority.low:
        color = AppColors.success;
        icon = Icons.arrow_downward;
        break;
      case ComplaintPriority.medium:
        color = AppColors.warning;
        icon = Icons.remove;
        break;
      case ComplaintPriority.high:
        color = AppColors.error;
        icon = Icons.arrow_upward;
        break;
      case ComplaintPriority.urgent:
        color = AppColors.error;
        icon = Icons.priority_high;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 10,
            color: color,
          ),
          const SizedBox(width: 2),
          Text(
            complaint.priority.displayName,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Color _getBorderColor() {
    switch (complaint.priority) {
      case ComplaintPriority.urgent:
        return AppColors.error.withValues(alpha:0.5);
      case ComplaintPriority.high:
        return AppColors.error.withValues(alpha:0.3);
      default:
        return AppColors.border;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
    } else if (difference < 7) {
      return '${difference}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
