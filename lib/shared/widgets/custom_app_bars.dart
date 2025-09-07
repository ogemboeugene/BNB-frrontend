import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';

/// Beautiful gradient AppBar for WillingHost branding
class GradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final PreferredSizeWidget? bottom;
  final double elevation;
  final bool centerTitle;
  final Color? backgroundColor;
  final List<Color>? gradientColors;
  final AlignmentGeometry? gradientBegin;
  final AlignmentGeometry? gradientEnd;

  const GradientAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.bottom,
    this.elevation = 0,
    this.centerTitle = true,
    this.backgroundColor,
    this.gradientColors,
    this.gradientBegin,
    this.gradientEnd,
  });

  @override
  Widget build(BuildContext context) {
    final colors = gradientColors ?? [AppColors.primaryPurple, AppColors.primaryPink];
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: gradientBegin ?? Alignment.topLeft,
          end: gradientEnd ?? Alignment.bottomRight,
        ),
      ),
      child: AppBar(
        title: Text(
          title,
          style: AppTextStyles.appBarTitle,
        ),
        actions: actions,
        leading: leading,
        automaticallyImplyLeading: automaticallyImplyLeading,
        bottom: bottom,
        elevation: elevation,
        centerTitle: centerTitle,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.onPrimaryText,
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
        kToolbarHeight + (bottom?.preferredSize.height ?? 0.0),
      );
}

/// Custom app bar with search functionality
class SearchAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final String searchHint;
  final Function(String)? onSearchChanged;
  final VoidCallback? onSearchClear;
  final List<Widget>? actions;
  final bool isSearching;
  final TextEditingController? searchController;

  const SearchAppBar({
    super.key,
    required this.title,
    this.searchHint = 'Search...',
    this.onSearchChanged,
    this.onSearchClear,
    this.actions,
    this.isSearching = false,
    this.searchController,
  });

  @override
  State<SearchAppBar> createState() => _SearchAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _SearchAppBarState extends State<SearchAppBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  late TextEditingController _searchController;
  bool _isSearchMode = false;

  @override
  void initState() {
    super.initState();
    _searchController = widget.searchController ?? TextEditingController();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: AppConstants.mediumAnimationDuration),
      vsync: this,
    );
    _slideAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    if (widget.isSearching) {
      _isSearchMode = true;
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    if (widget.searchController == null) {
      _searchController.dispose();
    }
    super.dispose();
  }

  void _toggleSearchMode() {
    setState(() {
      _isSearchMode = !_isSearchMode;
    });

    if (_isSearchMode) {
      _animationController.forward();
    } else {
      _animationController.reverse();
      _searchController.clear();
      widget.onSearchClear?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.appBarGradient,
      ),
      child: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: AnimatedBuilder(
          animation: _slideAnimation,
          builder: (context, child) {
            return Stack(
              children: [
                // Normal title
                Transform.translate(
                  offset: Offset(-300 * _slideAnimation.value, 0),
                  child: Opacity(
                    opacity: 1 - _slideAnimation.value,
                    child: Text(
                      widget.title,
                      style: AppTextStyles.appBarTitle,
                    ),
                  ),
                ),
                // Search field
                Transform.translate(
                  offset: Offset(300 * (1 - _slideAnimation.value), 0),
                  child: Opacity(
                    opacity: _slideAnimation.value,
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha:0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: widget.onSearchChanged,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.onPrimaryText,
                        ),
                        decoration: InputDecoration(
                          hintText: widget.searchHint,
                          hintStyle: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.onPrimaryText.withValues(alpha:0.7),
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: AppColors.onPrimaryText,
                            size: 20,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppConstants.defaultPadding,
                            vertical: AppConstants.smallPadding,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          IconButton(
            onPressed: _toggleSearchMode,
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: AppConstants.shortAnimationDuration),
              child: Icon(
                _isSearchMode ? Icons.close : Icons.search,
                key: ValueKey(_isSearchMode),
                color: AppColors.onPrimaryText,
              ),
            ),
          ),
          if (widget.actions != null) ...widget.actions!,
        ],
      ),
    );
  }
}

/// Simple header widget with gradient background
class GradientHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? child;
  final double height;
  final EdgeInsetsGeometry? padding;
  final List<Color>? gradientColors;

  const GradientHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.child,
    this.height = 120,
    this.padding,
    this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    final colors = gradientColors ?? [AppColors.primaryPurple, AppColors.primaryPink];
    
    return Container(
      height: height,
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: child ??
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.h3.copyWith(
                  color: AppColors.onPrimaryText,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: AppConstants.smallPadding),
                Text(
                  subtitle!,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.onPrimaryText.withValues(alpha:0.9),
                  ),
                ),
              ],
            ],
          ),
    );
  }
}
