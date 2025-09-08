import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/simple_bnb.dart';
import '../providers/simple_bnb_provider.dart';

/// Widget for displaying featured BNBs in a horizontal scrollable list
class FeaturedBnbsSection extends StatelessWidget {
  const FeaturedBnbsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SimpleBnbProvider>(
      builder: (context, provider, child) {
        if (provider.isFeaturedLoading) {
          return const SizedBox(
            height: 200,
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (provider.featuredBnbs.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(
                    Icons.star,
                    color: Colors.amber,
                    size: 24,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Featured Properties',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 320,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: provider.featuredBnbs.length,
                itemBuilder: (context, index) {
                  final bnb = provider.featuredBnbs[index];
                  return Container(
                    width: 280,
                    margin: EdgeInsets.only(
                      right: index < provider.featuredBnbs.length - 1 ? 16 : 0,
                    ),
                    child: _FeaturedBnbCard(
                      bnb: bnb,
                      onTap: () => _onBnbTap(context, bnb),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  void _onBnbTap(BuildContext context, SimpleBnb bnb) {
    // Navigate to BNB detail screen
    // Navigator.pushNamed(context, '/bnb-detail', arguments: bnb.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Tapped on featured property: ${bnb.name}')),
    );
  }
}

/// Specialized card widget for featured BNBs
class _FeaturedBnbCard extends StatelessWidget {
  final SimpleBnb bnb;
  final VoidCallback? onTap;

  const _FeaturedBnbCard({
    required this.bnb,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image section with featured badge
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                      child: AspectRatio(
                        aspectRatio: 16 / 10,
                        child: _buildImage(),
                      ),
                    ),
                    
                    // Featured badge
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star,
                              size: 12,
                              color: Colors.white,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'FEATURED',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Availability badge
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: bnb.availability 
                              ? Colors.green 
                              : Colors.red.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          bnb.availability ? 'Available' : 'Unavailable',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Content section
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          bnb.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 4),

                        // Location
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: AppColors.darkGrey,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                bnb.location,
                                style: const TextStyle(
                                  color: AppColors.darkGrey,
                                  fontSize: 12,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // Property details
                        Row(
                          children: [
                            _buildDetailChip(Icons.bed_outlined, '${bnb.bedrooms}'),
                            const SizedBox(width: 8),
                            _buildDetailChip(Icons.bathtub_outlined, '${bnb.bathrooms}'),
                            const SizedBox(width: 8),
                            _buildDetailChip(Icons.people_outline, '${bnb.maxGuests}'),
                          ],
                        ),

                        const Spacer(),

                        // Price
                        Row(
                          children: [
                            Text(
                              '\$${bnb.pricePerNight.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const Text(
                              ' / night',
                              style: TextStyle(
                                color: AppColors.darkGrey,
                                fontSize: 12,
                              ),
                            ),
                            const Spacer(),
                            const Icon(
                              Icons.arrow_forward,
                              size: 16,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (bnb.imageUrl != null && bnb.imageUrl!.isNotEmpty) {
      return Image.network(
        bnb.imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
      );
    } else {
      return _buildPlaceholderImage();
    }
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: AppColors.lightGrey.withValues(alpha: 0.3),
      child: const Center(
        child: Icon(
          Icons.home_outlined,
          size: 48,
          color: AppColors.darkGrey,
        ),
      ),
    );
  }

  Widget _buildDetailChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.lightGrey.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: AppColors.darkGrey,
          ),
          const SizedBox(width: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.darkGrey,
            ),
          ),
        ],
      ),
    );
  }
}