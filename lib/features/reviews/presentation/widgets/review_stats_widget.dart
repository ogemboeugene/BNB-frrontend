import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/star_rating.dart';
import '../../data/models/review.dart';

/// Widget for displaying review statistics and rating breakdown
class ReviewStatsWidget extends StatelessWidget {
  final ReviewStats stats;
  final Function(int rating)? onRatingTap;

  const ReviewStatsWidget({
    super.key,
    required this.stats,
    this.onRatingTap,
  });

  @override
  Widget build(BuildContext context) {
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
          // Overall rating
          _buildOverallRating(),
          
          const SizedBox(height: AppConstants.defaultPadding),
          
          // Rating breakdown
          _buildRatingBreakdown(),
          
          if (stats.recentReviews.isNotEmpty) ...[
            const SizedBox(height: AppConstants.defaultPadding),
            const Divider(),
            const SizedBox(height: AppConstants.defaultPadding),
            _buildRecentReviews(),
          ],
        ],
      ),
    );
  }

  Widget _buildOverallRating() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Large rating number
        Text(
          stats.averageRating.toStringAsFixed(1),
          style: AppTextStyles.h2.copyWith(
            color: AppColors.primaryText,
            fontWeight: FontWeight.bold,
          ),
        ),
        
        const SizedBox(width: AppConstants.defaultPadding),
        
        // Stars and total count
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StarRating(
                rating: stats.averageRating,
                size: 20,
                color: AppColors.warning,
              ),
              const SizedBox(height: 4),
              Text(
                '${stats.totalReviews} ${stats.totalReviews == 1 ? 'review' : 'reviews'}',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.secondaryText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRatingBreakdown() {
    final maxCount = stats.ratingBreakdown.values.reduce((a, b) => a > b ? a : b);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rating Breakdown',
          style: AppTextStyles.bodyLarge.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.primaryText,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        for (int rating = 5; rating >= 1; rating--)
          _buildRatingBar(rating, maxCount),
      ],
    );
  }

  Widget _buildRatingBar(int rating, int maxCount) {
    final count = stats.ratingBreakdown[rating.toString()] ?? 0;
    final percentage = maxCount > 0 ? count / maxCount : 0.0;
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: InkWell(
        onTap: onRatingTap != null ? () => onRatingTap!(rating) : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              // Rating number
              SizedBox(
                width: 16,
                child: Text(
                  rating.toString(),
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.primaryText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              
              const SizedBox(width: AppConstants.smallPadding),
              
              // Star
              Icon(
                Icons.star,
                size: 16,
                color: AppColors.warning,
              ),
              
              const SizedBox(width: AppConstants.smallPadding),
              
              // Progress bar
              Expanded(
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.lightGrey,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: percentage,
                    child: Container(
                      decoration: BoxDecoration(
                        color: _getRatingColor(rating),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: AppConstants.smallPadding),
              
              // Count
              SizedBox(
                width: 32,
                child: Text(
                  count.toString(),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.secondaryText,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentReviews() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Highlights',
          style: AppTextStyles.bodyLarge.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.primaryText,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        ...stats.recentReviews.take(3).map((review) => _buildRecentReviewItem(review)),
      ],
    );
  }

  Widget _buildRecentReviewItem(Review review) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.smallPadding),
      child: Container(
        padding: const EdgeInsets.all(AppConstants.smallPadding),
        decoration: BoxDecoration(
          color: AppColors.lightGrey.withValues(alpha:0.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StarRating(
                  rating: review.rating.toDouble(),
                  size: 14,
                  color: AppColors.warning,
                ),
                const SizedBox(width: AppConstants.smallPadding),
                Text(
                  review.user?.name ?? 'Anonymous',
                  style: AppTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.primaryText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              review.comment.length > 100 
                  ? '${review.comment.substring(0, 100)}...'
                  : review.comment,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.secondaryText,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Color _getRatingColor(int rating) {
    switch (rating) {
      case 5:
        return AppColors.success;
      case 4:
        return AppColors.success.withValues(alpha:0.7);
      case 3:
        return AppColors.warning;
      case 2:
        return AppColors.warning.withValues(alpha:0.7);
      case 1:
        return AppColors.error;
      default:
        return AppColors.lightGrey;
    }
  }
}