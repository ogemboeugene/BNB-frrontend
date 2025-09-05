import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/app_providers.dart';
import '../../../../shared/widgets/custom_app_bars.dart';
import '../../../../shared/widgets/loading_indicators.dart';
import '../../../../shared/widgets/bnb_card.dart';
import '../../data/models/bnb.dart';
import '../providers/bnb_provider.dart';

/// Main BNB listing screen with search and filtering
class BnbListScreen extends StatefulWidget {
  const BnbListScreen({super.key});

  @override
  State<BnbListScreen> createState() => _BnbListScreenState();
}

class _BnbListScreenState extends State<BnbListScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _setupScrollListener();
    _loadInitialData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: AppConstants.mediumAnimationDuration),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _animationController.forward();
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        // Load more when near bottom
        _loadMoreBnbs();
      }
    });
  }

  Future<void> _loadInitialData() async {
    final bnbProvider = context.bnbProvider;
    await Future.wait([
      bnbProvider.loadBnbs(refresh: true),
      bnbProvider.loadFeaturedBnbs(),
    ]);
  }

  Future<void> _loadMoreBnbs() async {
    final bnbProvider = context.bnbProvider;
    if (bnbProvider.hasMorePages && !bnbProvider.isLoading) {
      await bnbProvider.loadMoreBnbs();
    }
  }

  Future<void> _refreshBnbs() async {
    final bnbProvider = context.bnbProvider;
    await bnbProvider.loadBnbs(refresh: true);
  }

  void _onSearchChanged(String query) {
    if (query.isEmpty) {
      context.bnbProvider.clearSearch();
    } else {
      context.bnbProvider.searchBnbs(query);
    }
  }

  void _onBnbTap(Bnb bnb) {
    // Navigate to BNB detail screen
    // TODO: Implement navigation to detail screen
    context.bnbProvider.setSelectedBnb(bnb);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Selected: ${bnb.name}'),
        backgroundColor: AppColors.primaryPink,
      ),
    );
  }

  void _onFavoriteTap(Bnb bnb) {
    // TODO: Implement favorite functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${bnb.name} to favorites'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(
        title: 'Find Your Perfect Stay',
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshBnbs,
        color: AppColors.primaryPink,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              // Search and Filter Section
              _buildSearchSection(),
              
              // Content Section
              Expanded(
                child: _buildContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchSection() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search Bar
          Container(
            decoration: BoxDecoration(
              color: AppColors.inputBackground,
              borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
              border: Border.all(color: AppColors.inputBorder),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search by location or property name...',
                hintStyle: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.mediumGrey,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: AppColors.mediumGrey,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                        icon: Icon(
                          Icons.clear,
                          color: AppColors.mediumGrey,
                        ),
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.defaultPadding,
                  vertical: AppConstants.defaultPadding,
                ),
              ),
            ),
          ),
          
          const SizedBox(height: AppConstants.defaultPadding),
          
          // Filter and Sort Row
          Row(
            children: [
              // Filter Button
              Expanded(
                child: InkWell(
                  onTap: _showFilterBottomSheet,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.defaultPadding,
                      vertical: AppConstants.smallPadding,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primaryPink),
                      borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.filter_list,
                          color: AppColors.primaryPink,
                          size: 20,
                        ),
                        const SizedBox(width: AppConstants.smallPadding),
                        Text(
                          'Filters',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.primaryPink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: AppConstants.defaultPadding),
              
              // Sort Button
              Expanded(
                child: InkWell(
                  onTap: _showSortBottomSheet,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.defaultPadding,
                      vertical: AppConstants.smallPadding,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.primaryPurple),
                      borderRadius: BorderRadius.circular(AppConstants.buttonBorderRadius),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.sort,
                          color: AppColors.primaryPurple,
                          size: 20,
                        ),
                        const SizedBox(width: AppConstants.smallPadding),
                        Text(
                          'Sort',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.primaryPurple,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Consumer<BnbProvider>(
      builder: (context, bnbProvider, child) {
        if (bnbProvider.isLoading && bnbProvider.bnbs.isEmpty) {
          return const Center(child: LoadingSpinner());
        }

        if (bnbProvider.hasError && bnbProvider.bnbs.isEmpty) {
          return _buildErrorState(bnbProvider.errorMessage ?? 'Failed to load BNBs');
        }

        // Determine which list to show
        final List<Bnb> bnbsToShow = _searchController.text.isNotEmpty
            ? bnbProvider.searchResults
            : bnbProvider.bnbs;

        if (bnbsToShow.isEmpty) {
          return _buildEmptyState();
        }

        return _buildBnbList(bnbsToShow, bnbProvider);
      },
    );
  }

  Widget _buildBnbList(List<Bnb> bnbs, BnbProvider bnbProvider) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      itemCount: bnbs.length + (bnbProvider.hasMorePages ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == bnbs.length) {
          // Loading indicator for pagination
          return const Padding(
            padding: EdgeInsets.all(AppConstants.defaultPadding),
            child: Center(child: LoadingSpinner()),
          );
        }

        final bnb = bnbs[index];
        return BnbCard(
          bnb: bnb,
          onTap: () => _onBnbTap(bnb),
          onFavorite: () => _onFavoriteTap(bnb),
          isFavorite: false, // TODO: Implement favorite state
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: AppColors.mediumGrey,
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Text(
            _searchController.text.isNotEmpty 
                ? 'No properties found' 
                : 'No properties available',
            style: AppTextStyles.h6.copyWith(
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: AppConstants.smallPadding),
          Text(
            _searchController.text.isNotEmpty 
                ? 'Try adjusting your search criteria'
                : 'Check back later for new listings',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.mediumGrey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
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
            'Oops! Something went wrong',
            style: AppTextStyles.h6.copyWith(
              color: AppColors.error,
            ),
          ),
          const SizedBox(height: AppConstants.smallPadding),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.largePadding,
            ),
            child: Text(
              message,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.secondaryText,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppConstants.largePadding),
          ElevatedButton.icon(
            onPressed: _refreshBnbs,
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryPink,
              foregroundColor: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.cardBorderRadius),
        ),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            padding: const EdgeInsets.all(AppConstants.largePadding),
            child: Column(
              children: [
                // Handle
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.mediumGrey,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: AppConstants.defaultPadding),
                Text(
                  'Filter Properties',
                  style: AppTextStyles.h5.copyWith(
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: AppConstants.largePadding),
                // TODO: Implement filter options
                Text(
                  'Filter options coming soon...',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.mediumGrey,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.cardBorderRadius),
        ),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(AppConstants.largePadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.mediumGrey,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: AppConstants.defaultPadding),
              Text(
                'Sort Properties',
                style: AppTextStyles.h5.copyWith(
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: AppConstants.largePadding),
              // TODO: Implement sort options
              ...['Price: Low to High', 'Price: High to Low', 'Rating', 'Newest'].map(
                (option) => ListTile(
                  title: Text(option),
                  onTap: () {
                    Navigator.pop(context);
                    // TODO: Implement sorting
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}