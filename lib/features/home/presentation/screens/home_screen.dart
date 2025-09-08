import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/app_providers.dart';
import '../../../../shared/widgets/custom_app_bars.dart';
import '../../../../shared/widgets/bnb_card.dart';
import '../../../bnb/presentation/screens/simple_bnb_list_screen.dart';
import '../../../bnb/presentation/providers/bnb_provider.dart';

/// Home screen with featured BNBs and quick actions
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadInitialData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: AppConstants.longAnimationDuration),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _animationController.forward();
  }

  Future<void> _loadInitialData() async {
    final bnbProvider = context.bnbProvider;
    final authProvider = context.authProvider;
    
    // Load featured BNBs if we don't have any data, with retry logic
    final featuredTask = bnbProvider.featuredBnbs.isEmpty 
        ? bnbProvider.loadFeaturedBnbs().catchError((e) {
            // On error, return gracefully 
            return null;
          })
        : Future.value();
    
    await Future.wait([
      featuredTask,
      if (authProvider.isAuthenticated && authProvider.hasElevatedPrivileges && bnbProvider.bnbs.isEmpty)
        bnbProvider.loadBnbs().catchError((e) => null),
    ]);
  }

  Future<void> _refresh() async {
    await _loadInitialData();
  }

  void _navigateToAllBnbs() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SimpleBnbListScreen(),
      ),
    );
  }

  void _navigateToMyBnbs() {
    // TODO: Implement my BNBs screen
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('My BNBs screen coming soon...'),
        backgroundColor: AppColors.primaryPink,
      ),
    );
  }

  void _navigateToAddBnb() {
    context.push('/add-bnb');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'Welcome to WillingHost',
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () {
              context.push('/notifications');
            },
            icon: Icon(
              Icons.notifications_outlined,
              color: AppColors.white,
            ),
          ),
          IconButton(
            onPressed: () {
              context.push('/profile');
            },
            icon: Icon(
              Icons.account_circle_outlined,
              color: AppColors.white,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        color: AppColors.primaryPink,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome Section
                  _buildWelcomeSection(),
                  
                  // Quick Actions
                  _buildQuickActions(),
                  
                  // Featured BNBs Section
                  _buildFeaturedSection(),
                  
                  // My BNBs Section (for owners/caretakers)
                  if (context.hasElevatedPrivileges)
                    _buildMyBnbsSection(),
                  
                  // Bottom padding
                  const SizedBox(height: AppConstants.largePadding),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryPurple,
            AppColors.primaryPink,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.largePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello ${context.userName}! 👋',
              style: AppTextStyles.h4.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.smallPadding),
            Text(
              'Discover amazing places to stay',
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.white.withValues(alpha:0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: AppTextStyles.h6.copyWith(
              color: AppColors.primaryText,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Row(
            children: [
              Expanded(
                child: _buildActionCard(
                  icon: Icons.search,
                  title: 'Browse All',
                  subtitle: 'View all properties',
                  color: AppColors.primaryPink,
                  onTap: _navigateToAllBnbs,
                ),
              ),
              const SizedBox(width: AppConstants.defaultPadding),
              if (context.hasElevatedPrivileges) ...[
                Expanded(
                  child: _buildActionCard(
                    icon: Icons.home_work,
                    title: 'My Properties',
                    subtitle: 'Manage your BNBs',
                    color: AppColors.primaryPurple,
                    onTap: _navigateToMyBnbs,
                  ),
                ),
                const SizedBox(width: AppConstants.defaultPadding),
                Expanded(
                  child: _buildActionCard(
                    icon: Icons.add_home,
                    title: 'Add Property',
                    subtitle: 'List new BNB',
                    color: AppColors.success,
                    onTap: _navigateToAddBnb,
                  ),
                ),
              ] else
                Expanded(
                  child: _buildActionCard(
                    icon: Icons.favorite,
                    title: 'Favorites',
                    subtitle: 'Your saved places',
                    color: AppColors.error,
                    onTap: () {
                      // TODO: Navigate to favorites
                    },
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
      child: Container(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        decoration: BoxDecoration(
          color: color.withValues(alpha:0.1),
          borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
          border: Border.all(color: color.withValues(alpha:0.3)),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 32,
            ),
            const SizedBox(height: AppConstants.smallPadding),
            Text(
              title,
              style: AppTextStyles.bodyLarge.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.secondaryText,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedSection() {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Featured Properties',
                style: AppTextStyles.h6.copyWith(
                  color: AppColors.primaryText,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: _navigateToAllBnbs,
                child: Text(
                  'View All',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.primaryPink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Consumer<BnbProvider>(
            builder: (context, provider, child) {
              if (provider.isLoading && provider.featuredBnbs.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppConstants.largePadding),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (provider.featuredBnbs.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(AppConstants.largePadding),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundGrey,
                    borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.star_outline,
                        size: 48,
                        color: AppColors.mediumGrey,
                      ),
                      const SizedBox(height: AppConstants.defaultPadding),
                      Text(
                        'No featured properties yet',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return SizedBox(
                height: 280,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: provider.featuredBnbs.length,
                  itemBuilder: (context, index) {
                    final bnb = provider.featuredBnbs[index];
                    return Container(
                      width: 280,
                      height: 280,
                      margin: EdgeInsets.only(
                        right: index < provider.featuredBnbs.length - 1 
                            ? AppConstants.defaultPadding 
                            : 0,
                      ),
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Image section
                            ClipRRect(
                              child: AspectRatio(
                                aspectRatio: 16 / 9,
                                child: Container(
                                  color: AppColors.backgroundGrey,
                                  child: Icon(
                                    Icons.home_outlined,
                                    size: 48,
                                    color: AppColors.mediumGrey,
                                  ),
                                ),
                              ),
                            ),
                            // Content section with fixed height
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      bnb.toBnb().name,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${bnb.toBnb().city}, ${bnb.toBnb().state}',
                                      style: const TextStyle(
                                        color: AppColors.mediumGrey,
                                        fontSize: 14,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const Spacer(),
                                    Text(
                                      '\$${bnb.toBnb().pricePerNight.toStringAsFixed(0)}/night',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primaryPink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMyBnbsSection() {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.isCaretaker ? 'Managed Properties' : 'My Properties',
                style: AppTextStyles.h6.copyWith(
                  color: AppColors.primaryText,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: _navigateToMyBnbs,
                child: Text(
                  'View All',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.primaryPink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Consumer<BnbProvider>(
            builder: (context, bnbProvider, child) {
              final myBnbs = context.isCaretaker 
                  ? bnbProvider.managedBnbs 
                  : bnbProvider.myBnbs;

              if (myBnbs.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(AppConstants.largePadding),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundGrey,
                    borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.add_home,
                        size: 48,
                        color: AppColors.mediumGrey,
                      ),
                      const SizedBox(height: AppConstants.defaultPadding),
                      Text(
                        context.isCaretaker 
                            ? 'No properties to manage yet'
                            : 'No properties listed yet',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: AppConstants.smallPadding),
                      if (!context.isCaretaker)
                        TextButton(
                          onPressed: _navigateToAddBnb,
                          child: Text(
                            'Add Your First Property',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.primaryPink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }

              return Column(
                children: myBnbs.take(3).map((bnb) => Padding(
                  padding: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
                  child: BnbCard(
                    bnb: bnb,
                    onTap: () {
                      // TODO: Navigate to BNB detail/management
                    },
                    showActions: false,
                  ),
                )).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
