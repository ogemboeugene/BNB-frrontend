import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/custom_button.dart';

/// Dialog for reporting a review as inappropriate
class ReviewReportDialog extends StatefulWidget {
  final int reviewId;
  final Function(int reviewId, String reason) onReport;

  const ReviewReportDialog({
    super.key,
    required this.reviewId,
    required this.onReport,
  });

  @override
  State<ReviewReportDialog> createState() => _ReviewReportDialogState();
}

class _ReviewReportDialogState extends State<ReviewReportDialog> {
  String? _selectedReason;
  final _customReasonController = TextEditingController();
  bool _isSubmitting = false;

  final List<String> _reportReasons = [
    'Inappropriate language or content',
    'Spam or fake review',
    'Personal attack or harassment',
    'Discriminatory content',
    'Unrelated to the property',
    'Violates privacy',
    'Other',
  ];

  @override
  void dispose() {
    _customReasonController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    if (_selectedReason == null) return;

    final reason = _selectedReason == 'Other' 
        ? _customReasonController.text.trim()
        : _selectedReason!;

    if (reason.isEmpty) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      widget.onReport(widget.reviewId, reason);
      
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Review reported successfully. Thank you for your feedback.'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to report review. Please try again.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            Icons.flag,
            color: AppColors.error,
          ),
          const SizedBox(width: AppConstants.smallPadding),
          Text(
            'Report Review',
            style: AppTextStyles.h5,
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Help us maintain a safe and respectful community. Please select the reason for reporting this review:',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.secondaryText,
              ),
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            
            // Report reasons
            Column(
              children: _reportReasons.map((reason) {
                return RadioListTile<String>(
                  title: Text(
                    reason,
                    style: AppTextStyles.bodyMedium,
                  ),
                  value: reason,
                  groupValue: _selectedReason,
                  onChanged: (value) {
                    setState(() {
                      _selectedReason = value;
                    });
                  },
                  activeColor: AppColors.primaryPink,
                  contentPadding: EdgeInsets.zero,
                );
              }).toList(),
            ),
            
            // Custom reason input
            if (_selectedReason == 'Other') ...[
              const SizedBox(height: AppConstants.smallPadding),
              TextField(
                controller: _customReasonController,
                decoration: InputDecoration(
                  hintText: 'Please specify the reason...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColors.primaryPink),
                  ),
                ),
                maxLines: 3,
                style: AppTextStyles.bodyMedium,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: Text(
            'Cancel',
            style: TextStyle(color: AppColors.secondaryText),
          ),
        ),
        CustomButton(
          text: _isSubmitting ? 'Reporting...' : 'Report',
          onPressed: _isSubmitting ? () {} : _submitReport,
          enabled: !(_selectedReason == null || 
              (_selectedReason == 'Other' && _customReasonController.text.trim().isEmpty)),
          color: AppColors.error,
        ),
      ],
    );
  }
}