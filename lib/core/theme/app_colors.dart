import 'package:flutter/material.dart';

/// WillingHost brand colors with beautiful purple-pink gradient theme
class AppColors {
  // Primary Brand Colors
  static const Color primaryPurple = Color(0xFF662D91);
  static const Color primaryPink = Color(0xFFD91C77);
  static const Color primary = primaryPurple; // Alias for primary
  static const Color secondary = Color(0xFF06B6D4); // Cyan
  
  // Gradient Definition
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryPurple, primaryPink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Gradient variations for different UI elements
  static const LinearGradient buttonGradient = LinearGradient(
    colors: [primaryPurple, primaryPink],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient appBarGradient = LinearGradient(
    colors: [primaryPurple, primaryPink],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF7B3F98), Color(0xFFE63E85)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color dark = Color(0xFF1F2937);
  static const Color darkGrey = Color(0xFF333333);
  static const Color mediumGrey = Color(0xFF666666);
  static const Color lightGrey = Color(0xFF999999);
  static const Color backgroundGrey = Color(0xFFF5F5F5);
  static const Color cardBackground = Color(0xFFFAFAFA);
  static const Color surface = white; // Alias for surface
  static const Color border = Color(0xFFE0E0E0); // Border color

  // Semantic Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFFF5252);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);

  // Text Colors
  static const Color primaryText = Color(0xFF212121);
  static const Color secondaryText = Color(0xFF757575);
  static const Color textPrimary = primaryText; // Alias
  static const Color textSecondary = secondaryText; // Alias
  static const Color hintText = Color(0xFFBDBDBD);
  static const Color onPrimaryText = Color(0xFFFFFFFF);

  // Input Field Colors
  static const Color inputBackground = Color(0xFFF8F9FA);
  static const Color inputBorder = Color(0xFFE0E0E0);
  static const Color inputFocusedBorder = primaryPink;
  static const Color inputErrorBorder = error;

  // Availability Status Colors
  static const Color availableGreen = Color(0xFF4CAF50);
  static const Color unavailableRed = Color(0xFFFF5252);
  static const Color pendingOrange = Color(0xFFFF9800);

  // Shadow Colors
  static const Color shadowLight = Color(0x1A000000);
  static const Color shadowMedium = Color(0x33000000);
  static const Color shadowDark = Color(0x4D000000);

  // Overlay Colors
  static const Color overlayLight = Color(0x80FFFFFF);
  static const Color overlayDark = Color(0x80000000);

  // Shimmer Colors for loading states
  static const Color shimmerBase = Color(0xFFE0E0E0);
  static const Color shimmerHighlight = Color(0xFFF5F5F5);

  // Method to get color from gradient at specific position
  static Color getGradientColorAt(double t) {
    return Color.lerp(primaryPurple, primaryPink, t) ?? primaryPurple;
  }

  // Method to create gradient with custom opacity
  static LinearGradient getGradientWithOpacity(double opacity) {
    return LinearGradient(
      colors: [
        primaryPurple.withValues(alpha: opacity),
        primaryPink.withValues(alpha: opacity),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }
}
