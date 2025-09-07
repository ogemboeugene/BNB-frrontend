import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../features/bnb/data/models/bnb.dart';

/// Reusable BNB card widget for displaying BNB information
class BnbCard extends StatelessWidget {
  final Bnb bnb;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;
  final bool isFavorite;
  final bool showActions;

  const BnbCard({
    super.key,
    required this.bnb,
    this.onTap,
    this.onFavorite,
    this.isFavorite = false,
    this.showActions = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
            _buildImageSection(),
            
            // Content Section
            Padding(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and Rating
                  _buildTitleRow(),
                  
                  const SizedBox(height: AppConstants.smallPadding),
                  
                  // Location
                  _buildLocationInfo(),
                  
                  const SizedBox(height: AppConstants.smallPadding),
                  
                  // Property Details
                  _buildPropertyDetails(),
                  
                  const SizedBox(height: AppConstants.defaultPadding),
                  
                  // Price and Status
                  _buildPriceRow(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    final primaryImage = bnb.images.isNotEmpty 
        ? bnb.images.firstWhere(
            (img) => img.isPrimary, 
            orElse: () => bnb.images.first,
          )
        : null;

    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppConstants.cardBorderRadius),
          topRight: Radius.circular(AppConstants.cardBorderRadius),
        ),
        color: AppColors.backgroundGrey,
      ),
      child: Stack(
        children: [
          // Main Image
          if (primaryImage != null)
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppConstants.cardBorderRadius),
                topRight: Radius.circular(AppConstants.cardBorderRadius),
              ),
              child: CachedNetworkImage(
                imageUrl: primaryImage.url,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: AppColors.backgroundGrey,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryPink,
                      strokeWidth: 2,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: AppColors.backgroundGrey,
                  child: Icon(
                    Icons.image_not_supported,
                    color: AppColors.mediumGrey,
                    size: 48,
                  ),
                ),
              ),
            )
          else
            // Placeholder when no image
            Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppConstants.cardBorderRadius),
                  topRight: Radius.circular(AppConstants.cardBorderRadius),
                ),
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryPurple.withValues(alpha:0.3),
                    AppColors.primaryPink.withValues(alpha:0.3),
                  ],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.home,
                      color: AppColors.white,
                      size: 48,
                    ),
                    const SizedBox(height: AppConstants.smallPadding),
                    Text(
                      'No Image',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Status Badge
          if (bnb.isFeatured)
            Positioned(
              top: AppConstants.defaultPadding,
              left: AppConstants.defaultPadding,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.smallPadding,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryPink,
                  borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
                ),
                child: Text(
                  'Featured',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

          // Favorite Button
          if (showActions)
            Positioned(
              top: AppConstants.defaultPadding,
              right: AppConstants.defaultPadding,
              child: InkWell(
                onTap: onFavorite,
                child: Container(
                  padding: const EdgeInsets.all(AppConstants.smallPadding),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha:0.9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? AppColors.error : AppColors.mediumGrey,
                    size: 20,
                  ),
                ),
              ),
            ),

          // Image Count Badge
          if (bnb.images.length > 1)
            Positioned(
              bottom: AppConstants.defaultPadding,
              right: AppConstants.defaultPadding,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.smallPadding,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.dark.withValues(alpha:0.7),
                  borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.photo_library,
                      color: AppColors.white,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${bnb.images.length}',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTitleRow() {
    return Row(
      children: [
        Expanded(
          child: Text(
            bnb.name,
            style: AppTextStyles.h6.copyWith(
              color: AppColors.primaryText,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (bnb.averageRating != null && bnb.averageRating! > 0) ...[
          const SizedBox(width: AppConstants.smallPadding),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.smallPadding,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha:0.1),
              borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.star,
                  color: AppColors.warning,
                  size: 14,
                ),
                const SizedBox(width: 2),
                Text(
                  bnb.averageRating!.toStringAsFixed(1),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildLocationInfo() {
    return Row(
      children: [
        Icon(
          Icons.location_on,
          color: AppColors.mediumGrey,
          size: 16,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            '${bnb.city}, ${bnb.state}',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.secondaryText,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildPropertyDetails() {
    return Row(
      children: [
        _buildDetailChip(Icons.people, '${bnb.maxGuests} guests'),
        const SizedBox(width: AppConstants.smallPadding),
        _buildDetailChip(Icons.bed, '${bnb.bedrooms} bed'),
        const SizedBox(width: AppConstants.smallPadding),
        _buildDetailChip(Icons.bathroom, '${bnb.bathrooms} bath'),
      ],
    );
  }

  Widget _buildDetailChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.smallPadding,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.backgroundGrey,
        borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: AppColors.mediumGrey,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Price
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '\$${bnb.pricePerNight.toStringAsFixed(0)}',
                  style: AppTextStyles.h6.copyWith(
                    color: AppColors.primaryPink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  ' / night',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
            if (bnb.minimumStayNights > 1)
              Text(
                'Min ${bnb.minimumStayNights} nights',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.mediumGrey,
                ),
              ),
          ],
        ),
        
        // Status
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.smallPadding,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: bnb.isAvailableForBooking 
                ? AppColors.success.withValues(alpha:0.1)
                : AppColors.warning.withValues(alpha:0.1),
            borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
          ),
          child: Text(
            bnb.isAvailableForBooking ? 'Available' : 'Unavailable',
            style: AppTextStyles.caption.copyWith(
              color: bnb.isAvailableForBooking 
                  ? AppColors.success 
                  : AppColors.warning,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
