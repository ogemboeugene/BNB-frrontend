import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../../../../shared/widgets/star_rating_input.dart';
import '../providers/review_provider.dart';
import '../../data/models/review.dart';

/// Dialog for adding or editing a review
class AddReviewDialog extends StatefulWidget {
  final int bnbId;
  final Review? existingReview;

  const AddReviewDialog({
    super.key,
    required this.bnbId,
    this.existingReview,
  });

  @override
  State<AddReviewDialog> createState() => _AddReviewDialogState();
}

class _AddReviewDialogState extends State<AddReviewDialog> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  DateTime? _stayDate;
  int _rating = 5;
  final List<String> _selectedCategories = [];

  final List<String> _availableCategories = [
    'cleanliness',
    'communication',
    'check_in',
    'accuracy',
    'location',
    'value',
    'amenities',
    'wifi',
    'kitchen',
    'parking',
  ];

  @override
  void initState() {
    super.initState();
    
    if (widget.existingReview != null) {
      _commentController.text = widget.existingReview!.comment;
      _rating = widget.existingReview!.rating;
      _stayDate = widget.existingReview!.stayDate;
      _selectedCategories.addAll(widget.existingReview!.feedbackCategories ?? []);
    } else {
      // Default to last month for new reviews
      _stayDate = DateTime.now().subtract(const Duration(days: 30));
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _selectStayDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _stayDate ?? DateTime.now().subtract(const Duration(days: 30)),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'Select your stay date',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.primaryPink,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _stayDate = picked;
      });
    }
  }

  void _toggleCategory(String category) {
    setState(() {
      if (_selectedCategories.contains(category)) {
        _selectedCategories.remove(category);
      } else {
        _selectedCategories.add(category);
      }
    });
  }

  Future<void> _submitReview() async {
    if (!_formKey.currentState!.validate() || _stayDate == null) {
      return;
    }

    final provider = context.read<ReviewProvider>();
    bool success;

    if (widget.existingReview != null) {
      // Update existing review
      final updateRequest = ReviewUpdateRequest(
        rating: _rating,
        comment: _commentController.text.trim(),
      );
      success = await provider.updateReview(widget.existingReview!.id!, updateRequest);
    } else {
      // Create new review
      final request = ReviewRequest.create(
        rating: _rating,
        comment: _commentController.text.trim(),
        stayDate: _stayDate!,
        feedbackCategories: _selectedCategories.isNotEmpty ? _selectedCategories : null,
      );
      success = await provider.createReview(widget.bnbId, request);
    }

    if (success && mounted) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.existingReview != null 
                ? 'Review updated successfully!'
                : 'Review submitted successfully!',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.createError ?? provider.updateError ?? 'Failed to submit review',
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReviewProvider>(
      builder: (context, provider, child) {
        return LoadingOverlay(
          isLoading: provider.isCreatingReview || provider.isUpdatingReview,
          child: AlertDialog(
            title: Text(
              widget.existingReview != null ? 'Edit Review' : 'Add Review',
              style: AppTextStyles.h5,
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Rating section
                      Text(
                        'Rating *',
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppConstants.smallPadding),
                      StarRatingInput(
                        initialRating: _rating,
                        onRatingChanged: (rating) {
                          setState(() {
                            _rating = rating;
                          });
                        },
                      ),
                      const SizedBox(height: AppConstants.defaultPadding),

                      // Stay date section
                      Text(
                        'Stay Date *',
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppConstants.smallPadding),
                      InkWell(
                        onTap: _selectStayDate,
                        child: Container(
                          padding: const EdgeInsets.all(AppConstants.defaultPadding),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.lightGrey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                color: AppColors.secondaryText,
                              ),
                              const SizedBox(width: AppConstants.smallPadding),
                              Text(
                                _stayDate != null
                                    ? '${_stayDate!.day}/${_stayDate!.month}/${_stayDate!.year}'
                                    : 'Select stay date',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: _stayDate != null
                                      ? AppColors.primaryText
                                      : AppColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppConstants.defaultPadding),

                      // Comment section
                      CustomTextField(
                        controller: _commentController,
                        label: 'Review Comment',
                        hint: 'Share your experience...',
                        maxLines: 4,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your review';
                          }
                          if (value.trim().length < 10) {
                            return 'Review must be at least 10 characters long';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppConstants.defaultPadding),

                      // Feedback categories section
                      Text(
                        'Highlight Categories (Optional)',
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppConstants.smallPadding),
                      Text(
                        'Select areas that stood out during your stay',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: AppConstants.smallPadding),
                      Wrap(
                        spacing: AppConstants.smallPadding,
                        runSpacing: AppConstants.smallPadding,
                        children: _availableCategories.map((category) {
                          final isSelected = _selectedCategories.contains(category);
                          return FilterChip(
                            label: Text(_formatCategoryName(category)),
                            selected: isSelected,
                            onSelected: (_) => _toggleCategory(category),
                            backgroundColor: AppColors.lightGrey,
                            selectedColor: AppColors.primaryPink.withValues(alpha:0.2),
                            checkmarkColor: AppColors.primaryPink,
                            labelStyle: AppTextStyles.bodySmall.copyWith(
                              color: isSelected ? AppColors.primaryPink : AppColors.secondaryText,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Cancel',
                  style: TextStyle(color: AppColors.secondaryText),
                ),
              ),
              CustomButton(
                text: widget.existingReview != null ? 'Update' : 'Submit',
                onPressed: _submitReview,
                enabled: _stayDate != null,
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatCategoryName(String category) {
    return category
        .split('_')
        .map((word) => word.isNotEmpty 
            ? '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}'
            : '')
        .join(' ');
  }
}