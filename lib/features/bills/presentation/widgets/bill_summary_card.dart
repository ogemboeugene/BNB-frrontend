import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/bill_summary.dart';

/// Widget displaying bill summary statistics
class BillSummaryCard extends StatelessWidget {
  final BillSummary summary;

  const BillSummaryCard({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha:0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bill Summary',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          
          // First row - Total and Pending
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  'Total Bills',
                  summary.totalBills.toString(),
                  '\$${summary.totalAmount.toStringAsFixed(0)}',
                  Icons.receipt_long,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSummaryItem(
                  'Pending',
                  summary.pendingBills.toString(),
                  '\$${summary.pendingAmount.toStringAsFixed(0)}',
                  Icons.pending_actions,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Second row - Paid and Overdue
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  'Paid',
                  summary.paidBills.toString(),
                  '\$${summary.paidAmount.toStringAsFixed(0)}',
                  Icons.check_circle,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSummaryItem(
                  'Overdue',
                  summary.overdueBills.toString(),
                  '\$${summary.overdueAmount.toStringAsFixed(0)}',
                  Icons.warning,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String title, String count, String amount, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha:0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: Colors.white,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            count,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
