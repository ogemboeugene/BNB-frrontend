import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';

/// Custom input field with WillingHost branding and validation
class CustomTextField extends StatefulWidget {
  final String? label;
  final String? hint;
  final String? initialValue;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final int? maxLines;
  final int? maxLength;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function()? onTap;
  final void Function(String)? onSubmitted;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final String? errorText;
  final bool showError;
  final FocusNode? focusNode;
  final EdgeInsetsGeometry? contentPadding;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;

  const CustomTextField({
    super.key,
    this.label,
    this.hint,
    this.initialValue,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.maxLength,
    this.validator,
    this.onChanged,
    this.onTap,
    this.onSubmitted,
    this.prefixIcon,
    this.suffixIcon,
    this.errorText,
    this.showError = true,
    this.focusNode,
    this.contentPadding,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Color?> _borderColorAnimation;
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: AppConstants.shortAnimationDuration),
      vsync: this,
    );
    _borderColorAnimation = ColorTween(
      begin: AppColors.inputBorder,
      end: AppColors.inputFocusedBorder,
    ).animate(_animationController);

    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    _animationController.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
    if (_isFocused) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: AppTextStyles.inputLabel.copyWith(
              color: hasError 
                  ? AppColors.error 
                  : _isFocused 
                      ? AppColors.primaryPink 
                      : AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: AppConstants.smallPadding),
        ],
        AnimatedBuilder(
          animation: _borderColorAnimation,
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
                boxShadow: _isFocused && !hasError
                    ? [
                        BoxShadow(
                          color: AppColors.primaryPink.withValues(alpha:0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: TextFormField(
                controller: widget.controller,
                initialValue: widget.initialValue,
                focusNode: _focusNode,
                keyboardType: widget.keyboardType,
                obscureText: widget.obscureText,
                enabled: widget.enabled,
                readOnly: widget.readOnly,
                maxLines: widget.maxLines,
                maxLength: widget.maxLength,
                validator: widget.validator,
                onChanged: widget.onChanged,
                onTap: widget.onTap,
                onFieldSubmitted: widget.onSubmitted,
                textInputAction: widget.textInputAction,
                textCapitalization: widget.textCapitalization,
                style: AppTextStyles.inputText.copyWith(
                  color: widget.enabled 
                      ? AppColors.primaryText 
                      : AppColors.mediumGrey,
                ),
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintStyle: AppTextStyles.inputHint,
                  filled: true,
                  fillColor: widget.enabled 
                      ? AppColors.inputBackground 
                      : AppColors.lightGrey.withValues(alpha:0.5),
                  contentPadding: widget.contentPadding ??
                      const EdgeInsets.symmetric(
                        horizontal: AppConstants.defaultPadding,
                        vertical: AppConstants.defaultPadding,
                      ),
                  prefixIcon: widget.prefixIcon != null
                      ? Icon(
                          widget.prefixIcon,
                          color: hasError 
                              ? AppColors.error 
                              : _isFocused 
                                  ? AppColors.primaryPink 
                                  : AppColors.mediumGrey,
                        )
                      : null,
                  suffixIcon: widget.suffixIcon,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
                    borderSide: BorderSide(
                      color: hasError 
                          ? AppColors.error 
                          : _borderColorAnimation.value ?? AppColors.inputBorder,
                      width: hasError || _isFocused ? 2 : 1,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
                    borderSide: BorderSide(
                      color: hasError ? AppColors.error : AppColors.inputBorder,
                      width: hasError ? 2 : 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
                    borderSide: BorderSide(
                      color: hasError ? AppColors.error : AppColors.inputFocusedBorder,
                      width: 2,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
                    borderSide: const BorderSide(color: AppColors.error, width: 2),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
                    borderSide: const BorderSide(color: AppColors.error, width: 2),
                  ),
                  counterText: '',
                ),
              ),
            );
          },
        ),
        if (widget.showError && hasError) ...[
          const SizedBox(height: AppConstants.smallPadding / 2),
          Row(
            children: [
              const Icon(
                Icons.error_outline,
                size: 16,
                color: AppColors.error,
              ),
              const SizedBox(width: AppConstants.smallPadding / 2),
              Expanded(
                child: Text(
                  widget.errorText!,
                  style: AppTextStyles.inputError,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
