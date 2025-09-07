import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../data/models/bill.dart';

/// Widget displaying individual bill item in the list
class BillListItem extends StatelessWidget {
  final Bill bill;
  final Function(Bill) onPayPressed;

  const BillListItem({
    super.key,
    required this.bill,
    required this.onPayPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
                      bill.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      bill.type.displayName,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    bill.formattedAmount,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _buildStatusChip(),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Description
          if (bill.description.isNotEmpty) ...[
            Text(
              bill.description,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
          ],

          // Due Date Row
          Row(
            children: [
              Icon(
                Icons.calendar_today,
                size: 16,
                color: bill.isOverdue ? AppColors.error : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                'Due: ${_formatDate(bill.dueDate)}',
                style: TextStyle(
                  fontSize: 13,
                  color: bill.isOverdue ? AppColors.error : AppColors.textSecondary,
                  fontWeight: bill.isOverdue ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              if (bill.isOverdue) ...[
                const SizedBox(width: 8),
                const Text(
                  '(Overdue)',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),

          // Payment Info (if paid)
          if (bill.isPaid && bill.paidAt != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  size: 16,
                  color: AppColors.success,
                ),
                const SizedBox(width: 6),
                Text(
                  'Paid on ${_formatDate(bill.paidAt!)}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.success,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (bill.paymentMethod != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    'via ${_formatPaymentMethod(bill.paymentMethod!)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ],

          // Pay Button (if not paid)
          if (!bill.isPaid) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: bill.isOverdue ? 'Pay Now (Overdue)' : 'Pay Now',
                    onPressed: () => onPayPressed(bill),
                    style: bill.isOverdue ? CustomButtonStyle.outline : CustomButtonStyle.filled,
                    isFullWidth: true,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusChip() {
    Color color;
    IconData icon;

    switch (bill.status) {
      case BillStatus.pending:
        color = AppColors.warning;
        icon = Icons.pending;
        break;
      case BillStatus.paid:
        color = AppColors.success;
        icon = Icons.check_circle;
        break;
      case BillStatus.overdue:
        color = AppColors.error;
        icon = Icons.warning;
        break;
      case BillStatus.cancelled:
        color = AppColors.textSecondary;
        icon = Icons.cancel;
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
            bill.status.displayName,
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

  Color _getBorderColor() {
    if (bill.isOverdue) {
      return AppColors.error.withValues(alpha:0.3);
    } else if (bill.isPaid) {
      return AppColors.success.withValues(alpha:0.3);
    } else {
      return AppColors.border;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Tomorrow';
    } else if (difference == -1) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  String _formatPaymentMethod(String method) {
    switch (method.toLowerCase()) {
      case 'credit_card':
        return 'Credit Card';
      case 'bank_transfer':
        return 'Bank Transfer';
      case 'digital_wallet':
        return 'Digital Wallet';
      default:
        return method;
    }
  }
}
