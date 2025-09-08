import 'package:flutter/material.dart';
import '../../../bnb/data/models/bnb.dart';
import '../../../../core/theme/app_colors.dart';

/// Custom marker widget for BNBs on the map
class MapBnbMarker extends StatelessWidget {
  final Bnb bnb;
  final VoidCallback? onTap;

  const MapBnbMarker({
    super.key,
    required this.bnb,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: bnb.isFeatured ? AppColors.primary : AppColors.secondary,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha:0.3),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (bnb.isFeatured) ...[
                const Icon(
                  Icons.star,
                  color: Colors.white,
                  size: 12,
                ),
                const SizedBox(width: 2),
              ],
              Text(
                '\$${bnb.pricePerNight.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}