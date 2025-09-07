import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';

/// Custom loading overlay with branded circular progress indicator
class LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;
  final String? loadingText;
  final Color? backgroundColor;
  final Color? progressColor;

  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.loadingText,
    this.backgroundColor,
    this.progressColor,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Container(
            color: backgroundColor ?? AppColors.overlayLight,
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(AppConstants.largePadding),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadowMedium,
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          progressColor ?? AppColors.primaryPink,
                        ),
                      ),
                    ),
                    if (loadingText != null) ...[
                      const SizedBox(height: AppConstants.defaultPadding),
                      Text(
                        loadingText!,
                        style: AppTextStyles.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Simple circular progress indicator with brand colors
class BrandedProgressIndicator extends StatelessWidget {
  final double? size;
  final double strokeWidth;
  final Color? color;
  final Animation<Color?>? valueColor;

  const BrandedProgressIndicator({
    super.key,
    this.size = 24,
    this.strokeWidth = 3,
    this.color,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    Widget indicator = CircularProgressIndicator(
      strokeWidth: strokeWidth,
      valueColor: valueColor ?? 
          AlwaysStoppedAnimation<Color>(
            color ?? AppColors.primaryPink,
          ),
    );

    if (size != null) {
      indicator = SizedBox(
        width: size,
        height: size,
        child: indicator,
      );
    }

    return indicator;
  }
}

/// Linear progress indicator with gradient effect
class GradientProgressIndicator extends StatelessWidget {
  final double? value;
  final double height;
  final BorderRadius? borderRadius;
  final List<Color>? gradientColors;
  final Color? backgroundColor;

  const GradientProgressIndicator({
    super.key,
    this.value,
    this.height = 4,
    this.borderRadius,
    this.gradientColors,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = gradientColors ?? 
        [AppColors.primaryPurple, AppColors.primaryPink];
    
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.lightGrey,
        borderRadius: borderRadius ?? BorderRadius.circular(height / 2),
      ),
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.circular(height / 2),
        child: LinearProgressIndicator(
          value: value,
          backgroundColor: Colors.transparent,
          valueColor: AlwaysStoppedAnimation<Color>(
            colors.isNotEmpty ? colors.first : AppColors.primaryPink,
          ),
        ),
      ),
    );
  }
}

/// Pulsing loading animation for buttons
class PulsingLoadingButton extends StatefulWidget {
  final Widget child;
  final bool isLoading;
  final Duration duration;

  const PulsingLoadingButton({
    super.key,
    required this.child,
    required this.isLoading,
    this.duration = const Duration(milliseconds: 1000),
  });

  @override
  State<PulsingLoadingButton> createState() => _PulsingLoadingButtonState();
}

class _PulsingLoadingButtonState extends State<PulsingLoadingButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    if (widget.isLoading) {
      _animationController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(PulsingLoadingButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading && !oldWidget.isLoading) {
      _animationController.repeat(reverse: true);
    } else if (!widget.isLoading && oldWidget.isLoading) {
      _animationController.stop();
      _animationController.reset();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isLoading) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Opacity(
            opacity: _pulseAnimation.value,
            child: widget.child,
          ),
        );
      },
    );
  }
}
