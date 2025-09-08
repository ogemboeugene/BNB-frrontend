import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Custom cluster marker widget for grouped BNBs on the map
class MapClusterMarker extends StatelessWidget {
  final int count;
  final VoidCallback? onTap;

  const MapClusterMarker({
    super.key,
    required this.count,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: _getClusterColor(),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha:0.3),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: Text(
            count > 99 ? '99+' : count.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Color _getClusterColor() {
    if (count < 10) {
      return AppColors.primary;
    } else if (count < 50) {
      return AppColors.warning;
    } else {
      return AppColors.error;
    }
  }
}