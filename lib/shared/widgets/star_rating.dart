import 'package:flutter/material.dart';

/// Widget for displaying star ratings (read-only)
class StarRating extends StatelessWidget {
  final double rating;
  final int maxRating;
  final double size;
  final Color color;
  final Color emptyColor;

  const StarRating({
    super.key,
    required this.rating,
    this.maxRating = 5,
    this.size = 16.0,
    this.color = const Color(0xFFFFD700),
    this.emptyColor = const Color(0xFFE0E0E0),
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(maxRating, (index) {
        final starIndex = index + 1;
        
        if (starIndex <= rating.floor()) {
          // Full star
          return Icon(
            Icons.star,
            size: size,
            color: color,
          );
        } else if (starIndex == rating.floor() + 1 && rating % 1 != 0) {
          // Half star
          return SizedBox(
            width: size,
            height: size,
            child: Stack(
              children: [
                Icon(
                  Icons.star,
                  size: size,
                  color: emptyColor,
                ),
                ClipRect(
                  clipper: _HalfStarClipper(),
                  child: Icon(
                    Icons.star,
                    size: size,
                    color: color,
                  ),
                ),
              ],
            ),
          );
        } else {
          // Empty star
          return Icon(
            Icons.star,
            size: size,
            color: emptyColor,
          );
        }
      }),
    );
  }
}

class _HalfStarClipper extends CustomClipper<Rect> {
  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, 0, size.width / 2, size.height);
  }

  @override
  bool shouldReclip(CustomClipper<Rect> oldClipper) => false;
}