import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/custom_app_bars.dart';
import '../../../../shared/widgets/loading_indicators.dart';
import '../../../../shared/widgets/error_screens.dart';
import '../../data/models/simple_bnb.dart';
import '../providers/simple_bnb_provider.dart';
import '../widgets/bnb_card.dart';
import '../widgets/bnb_filter_dialog.dart';
import '../widgets/featured_bnbs_section.dart';

/// Simple BNB list screen with filtering and pagination
class SimpleBnbListScreen extends StatefulWidget {
  const SimpleBnbListScreen({super.key});

  @override
  State<SimpleBnbListScreen> createState() => _SimpleBnbListScreenState();
}

class _SimpleBnbListScreenState extends State<SimpleBnbListScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SimpleBnbProvider>().init();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      context.read<SimpleBnbProvider>().loadNextPage();
    }
  }

  Future<void> _onRefresh() async {
    await context.read<SimpleBnbProvider>().refresh();
  }

  void _onSearch(String query) {
    context.read<SimpleBnbProvider>().setFilters(name: query.isEmpty ? null : query);
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => const BnbFilterDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'Properties',
        actions: [
          IconButton(
            onPressed: _showFilterDialog,
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filter properties',
          ),
          IconButton(
            onPressed: _onRefresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Consumer<SimpleBnbProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.bnbs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  BrandedProgressIndicator(size: 40),
                  SizedBox(height: 16),
                  Text('Loading properties...'),
                ],
              ),
            );
          }

          if (provider.hasError && provider.bnbs.isEmpty) {
            return ErrorScreen(
              message: provider.error!,
              onAction: () => provider.loadBnbs(refresh: true),
              actionText: 'Retry',
            );
          }

          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: Column(
              children: [
                // Search bar
                Container(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search properties...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                _onSearch('');
                              },
                              icon: const Icon(Icons.clear),
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: _onSearch,
                  ),
                ),

                // Featured BNBs section
                if (provider.featuredBnbs.isNotEmpty) ...[
                  const FeaturedBnbsSection(),
                  const Divider(height: 32),
                ],

                // Active filters display
                if (_hasActiveFilters(provider)) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        const Text(
                          'Active filters:',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Wrap(
                            spacing: 8,
                            children: _buildFilterChips(provider),
                          ),
                        ),
                        TextButton(
                          onPressed: () => provider.clearFilters(),
                          child: const Text('Clear all'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // BNB list
                Expanded(
                  child: provider.bnbs.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.home_outlined,
                                size: 64,
                                color: AppColors.lightGrey,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No properties found',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.darkGrey,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Try adjusting your search or filters',
                                style: TextStyle(
                                  color: AppColors.lightGrey,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: provider.bnbs.length + (provider.isLoading ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index >= provider.bnbs.length) {
                              return const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(child: CircularProgressIndicator()),
                              );
                            }

                            final bnb = provider.bnbs[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: BnbCard(
                                bnb: bnb,
                                onTap: () => _onBnbTap(bnb),
                              ),
                            );
                          },
                        ),
                ),

                // Pagination info
                if (provider.paginationMeta != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Page ${provider.paginationMeta!['current_page']} of ${provider.paginationMeta!['last_page']}',
                          style: const TextStyle(color: AppColors.darkGrey),
                        ),
                        Text(
                          '${provider.paginationMeta!['total']} total properties',
                          style: const TextStyle(color: AppColors.darkGrey),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _onAddBnb(),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  bool _hasActiveFilters(SimpleBnbProvider provider) {
    return provider.availabilityFilter != null ||
        provider.locationFilter != null ||
        provider.minPriceFilter != null ||
        provider.maxPriceFilter != null ||
        provider.nameFilter != null;
  }

  List<Widget> _buildFilterChips(SimpleBnbProvider provider) {
    final chips = <Widget>[];

    if (provider.availabilityFilter != null) {
      chips.add(
        Chip(
          label: Text(provider.availabilityFilter! ? 'Available' : 'Unavailable'),
          deleteIcon: const Icon(Icons.close, size: 16),
          onDeleted: () => provider.setFilters(availability: null),
        ),
      );
    }

    if (provider.locationFilter != null) {
      chips.add(
        Chip(
          label: Text('Location: ${provider.locationFilter}'),
          deleteIcon: const Icon(Icons.close, size: 16),
          onDeleted: () => provider.setFilters(location: null),
        ),
      );
    }

    if (provider.minPriceFilter != null || provider.maxPriceFilter != null) {
      final minPrice = provider.minPriceFilter?.toString() ?? '0';
      final maxPrice = provider.maxPriceFilter?.toString() ?? '∞';
      chips.add(
        Chip(
          label: Text('Price: \$$minPrice - \$$maxPrice'),
          deleteIcon: const Icon(Icons.close, size: 16),
          onDeleted: () => provider.setFilters(minPrice: null, maxPrice: null),
        ),
      );
    }

    return chips;
  }

  void _onBnbTap(SimpleBnb bnb) {
    // Navigate to BNB detail screen
    // Navigator.pushNamed(context, '/bnb-detail', arguments: bnb.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Tapped on ${bnb.name}')),
    );
  }

  void _onAddBnb() {
    // Navigate to add BNB screen
    // Navigator.pushNamed(context, '/add-bnb');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Add new property')),
    );
  }
}