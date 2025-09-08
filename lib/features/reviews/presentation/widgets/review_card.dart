import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/star_rating.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../data/models/review.dart';
import 'review_report_dialog.dart';

/// Widget for displaying a single review
class ReviewCard extends StatelessWidget {
  final Review review;
  final Function(int reviewId, String reason)? onReport;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showActions;

  const ReviewCard({
    super.key,
    required this.review,
    this.onReport,
    this.onEdit,
    this.onDelete,
    this.showActions = true,
  });

  void _showReportDialog(BuildContext context) {
    if (onReport == null || review.id == null) return;

    showDialog(
      context: context,
      builder: (context) => ReviewReportDialog(
        reviewId: review.id!,
        onReport: onReport!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with user info and actions
            _buildHeader(context),
            
            const SizedBox(height: AppConstants.defaultPadding),
            
            // Rating
            _buildRating(),
            
            const SizedBox(height: AppConstants.smallPadding),
            
            // Comment
            _buildComment(),
            
            if (review.feedbackCategories?.isNotEmpty == true) ...[
              const SizedBox(height: AppConstants.defaultPadding),
              _buildFeedbackCategories(),
            ],
            
            const SizedBox(height: AppConstants.defaultPadding),
            
            // Footer with stay date and created date
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        // User avatar
        UserAvatar(
          imageUrl: review.user?.avatar,
          name: review.user?.name ?? 'Anonymous',
          size: 40,
        ),
        
        const SizedBox(width: AppConstants.defaultPadding),
        
        // User info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                review.user?.name ?? 'Anonymous',
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                ),
              ),
              if (review.createdAt != null)
                Text(
                  timeago.format(review.createdAt!),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.secondaryText,
                  ),
                ),
            ],
          ),
        ),
        
        // Action menu
        if (showActions)
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert,
              color: AppColors.secondaryText,
            ),
            onSelected: (value) {
              switch (value) {
                case 'edit':
                  onEdit?.call();
                  break;
                case 'delete':
                  onDelete?.call();
                  break;
                case 'report':
                  _showReportDialog(context);
                  break;
              }
            },
            itemBuilder: (context) => [
              if (onEdit != null)
                const PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    leading: Icon(Icons.edit),
                    title: Text('Edit'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              if (onDelete != null)
                const PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    leading: Icon(Icons.delete),
                    title: Text('Delete'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              if (onReport != null)
                const PopupMenuItem(
                  value: 'report',
                  child: ListTile(
                    leading: Icon(Icons.flag),
                    title: Text('Report'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _buildRating() {
    return Row(
      children: [
        StarRating(
          rating: review.rating.toDouble(),
          size: 18,
          color: AppColors.warning,
        ),
        const SizedBox(width: AppConstants.smallPadding),
        Text(
          '${review.rating}/5',
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.primaryText,
          ),
        ),
      ],
    );
  }

  Widget _buildComment() {
    return Text(
      review.comment,
      style: AppTextStyles.bodyMedium.copyWith(
        color: AppColors.primaryText,
        height: 1.5,
      ),
    );
  }

  Widget _buildFeedbackCategories() {
    return Wrap(
      spacing: AppConstants.smallPadding,
      runSpacing: AppConstants.smallPadding,
      children: review.feedbackCategories!.map((category) {
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.smallPadding,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: AppColors.primaryPink.withValues(alpha:0.1),
            borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
            border: Border.all(
              color: AppColors.primaryPink.withValues(alpha:0.3),
              width: 1,
            ),
          ),
          child: Text(
            _formatCategory(category),
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.primaryPink,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFooter() {
    return Row(
      children: [
        Icon(
          Icons.calendar_today,
          size: 16,
          color: AppColors.secondaryText,
        ),
        const SizedBox(width: 4),
        Text(
          'Stayed: ${_formatDate(review.stayDate)}',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.secondaryText,
          ),
        ),
        if (review.createdAt != null && 
            review.createdAt!.difference(review.stayDate).inDays > 7) ...[
          const SizedBox(width: AppConstants.defaultPadding),
          Icon(
            Icons.verified,
            size: 16,
            color: AppColors.success,
          ),
          const SizedBox(width: 4),
          Text(
            'Verified Stay',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

  String _formatCategory(String category) {
    // Convert snake_case to Title Case
    return category
        .split('_')
        .map((word) => word.isNotEmpty 
            ? '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}'
            : '')
        .join(' ');
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    
    return '${months[date.month - 1]} ${date.year}';
  }
}