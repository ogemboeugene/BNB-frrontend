import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../providers/review_provider.dart';
import '../widgets/review_card.dart';
import '../widgets/review_stats_widget.dart';
import '../widgets/add_review_dialog.dart';
import '../../../bnb/data/models/bnb.dart';

/// Screen for displaying and managing reviews for a BNB property
class ReviewScreen extends StatefulWidget {
  final Bnb bnb;
  final bool canAddReview;

  const ReviewScreen({
    super.key,
    required this.bnb,
    this.canAddReview = false,
  });

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late ScrollController _scrollController;
  int _selectedRatingFilter = 0; // 0 = all ratings

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    
    // Load reviews when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadInitialData() {
    final provider = context.read<ReviewProvider>();
    provider.loadPropertyReviews(widget.bnb.id!, refresh: true);
    provider.loadReviewStats(widget.bnb.id!);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      final provider = context.read<ReviewProvider>();
      if (!provider.isLoading && provider.hasMorePages) {
        provider.loadPropertyReviews(widget.bnb.id!);
      }
    }
  }

  void _showAddReviewDialog() async {
    final provider = context.read<ReviewProvider>();
    
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AddReviewDialog(bnbId: widget.bnb.id!),
    );

    if (result == true) {
      // Refresh reviews after adding new one
      provider.loadPropertyReviews(widget.bnb.id!, refresh: true);
      provider.loadReviewStats(widget.bnb.id!);
    }
  }

  void _filterByRating(int rating) {
    setState(() {
      _selectedRatingFilter = rating;
    });
  }

  List<Widget> _buildFilterChips() {
    return [
      _buildFilterChip('All', 0),
      for (int i = 5; i >= 1; i--)
        _buildFilterChip('$i ⭐', i),
    ];
  }

  Widget _buildFilterChip(String label, int rating) {
    final isSelected = _selectedRatingFilter == rating;
    
    return Padding(
      padding: const EdgeInsets.only(right: AppConstants.smallPadding),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => _filterByRating(rating),
        backgroundColor: AppColors.lightGrey,
        selectedColor: AppColors.primaryPink.withValues(alpha:0.2),
        checkmarkColor: AppColors.primaryPink,
        labelStyle: AppTextStyles.bodyMedium.copyWith(
          color: isSelected ? AppColors.primaryPink : AppColors.secondaryText,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: CustomAppBar(
        title: 'Reviews - ${widget.bnb.name}',
        actions: [
          if (widget.canAddReview)
            IconButton(
              icon: const Icon(Icons.add_comment),
              onPressed: _showAddReviewDialog,
              tooltip: 'Add Review',
            ),
        ],
      ),
      body: Consumer<ReviewProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.reviews.isEmpty) {
            return const LoadingOverlay(
              isLoading: true,
              child: SizedBox.expand(),
            );
          }

          if (provider.error != null && provider.reviews.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: AppConstants.defaultPadding),
                  Text(
                    'Error loading reviews',
                    style: AppTextStyles.h6,
                  ),
                  const SizedBox(height: AppConstants.smallPadding),
                  Text(
                    provider.error!,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.secondaryText,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppConstants.defaultPadding),
                  ElevatedButton(
                    onPressed: _loadInitialData,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (provider.reviews.isEmpty) {
            return EmptyState(
              icon: Icons.rate_review_outlined,
              message: widget.canAddReview 
                  ? 'Be the first to review this property!'
                  : 'This property hasn\'t received any reviews yet.',
              actionText: widget.canAddReview ? 'Add Review' : null,
              onAction: widget.canAddReview ? _showAddReviewDialog : null,
            );
          }

          // Filter reviews by rating if selected
          final filteredReviews = _selectedRatingFilter == 0
              ? provider.reviews
              : provider.getReviewsByRating(_selectedRatingFilter);

          return Column(
            children: [
              // Stats section
              if (provider.reviewStats != null)
                ReviewStatsWidget(
                  stats: provider.reviewStats!,
                  onRatingTap: _filterByRating,
                ),

              // Filter chips
              if (provider.reviews.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: _buildFilterChips()),
                  ),
                ),
                const Divider(height: 1),
              ],

              // Reviews list
              Expanded(
                child: filteredReviews.isEmpty
                    ? EmptyState(
                        icon: Icons.filter_list_off,
                        message: 'No reviews match the selected rating filter.',
                        actionText: 'Clear Filter',
                        onAction: () => _filterByRating(0),
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          await provider.loadPropertyReviews(
                            widget.bnb.id!, 
                            refresh: true,
                          );
                          await provider.loadReviewStats(widget.bnb.id!);
                        },
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(AppConstants.defaultPadding),
                          itemCount: filteredReviews.length + 
                              (provider.hasMorePages && _selectedRatingFilter == 0 ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index < filteredReviews.length) {
                              return ReviewCard(
                                review: filteredReviews[index],
                                onReport: (reviewId, reason) => 
                                    provider.reportReview(reviewId, reason),
                              );
                            } else {
                              // Loading indicator for pagination
                              return const Padding(
                                padding: EdgeInsets.all(AppConstants.defaultPadding),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: widget.canAddReview
          ? FloatingActionButton.extended(
              onPressed: _showAddReviewDialog,
              icon: const Icon(Icons.add_comment),
              label: const Text('Add Review'),
              backgroundColor: AppColors.primaryPink,
              foregroundColor: AppColors.white,
            )
          : null,
    );
  }
}