import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../bnb/data/models/bnb.dart';
import '../../../bnb/presentation/providers/bnb_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/bnb_card.dart';
import '../../../../shared/widgets/error_screens.dart';
import '../screens/search_filters_screen.dart';

/// Main search screen with search bar, filters, and results
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  BnbFilters _currentFilters = BnbFilters();
  bool _showSuggestions = false;
  List<String> _searchHistory = [];
  final List<String> _suggestions = [
    'New York, NY',
    'Los Angeles, CA', 
    'Miami, FL',
    'San Francisco, CA',
    'Chicago, IL',
    'Austin, TX',
    'Seattle, WA',
    'Denver, CO',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadSearchHistory();
    
    // Load initial BNBs
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BnbProvider>().searchBnbs('');
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadSearchHistory() {
    // TODO: Load from SharedPreferences
    setState(() {
      _searchHistory = ['Beach house', 'Downtown apartment', 'Mountain cabin'];
    });
  }

  void _saveToSearchHistory(String query) {
    if (query.trim().isEmpty) return;
    
    setState(() {
      _searchHistory.removeWhere((item) => item.toLowerCase() == query.toLowerCase());
      _searchHistory.insert(0, query.trim());
      if (_searchHistory.length > 10) {
        _searchHistory = _searchHistory.take(10).toList();
      }
    });
    
    // TODO: Save to SharedPreferences
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      final provider = context.read<BnbProvider>();
      if (!provider.isLoading && provider.hasMorePages) {
        provider.loadMoreBnbs();
      }
    }
  }

  void _performSearch(String query) {
    _saveToSearchHistory(query);
    setState(() {
      _showSuggestions = false;
      _currentFilters = _currentFilters.copyWith(searchQuery: query);
    });
    
    context.read<BnbProvider>().searchBnbs(query);
  }

  void _openFilters() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SearchFiltersScreen(
          initialFilters: _currentFilters,
          onFiltersApplied: (filters) {
            setState(() {
              _currentFilters = filters;
            });
            context.read<BnbProvider>().searchBnbs(filters.searchQuery ?? '');
          },
        ),
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _currentFilters = BnbFilters();
      _searchController.clear();
    });
    context.read<BnbProvider>().searchBnbs('');
  }

  void _clearSearchHistory() {
    setState(() {
      _searchHistory.clear();
    });
    // TODO: Clear from SharedPreferences
  }

  int _getActiveFiltersCount() {
    int count = 0;
    if (_currentFilters.location?.isNotEmpty == true) count++;
    if (_currentFilters.minPrice != null) count++;
    if (_currentFilters.maxPrice != null) count++;
    if (_currentFilters.propertyType != null) count++;
    if (_currentFilters.guests > 1) count++;
    if (_currentFilters.bedrooms > 0) count++;
    if (_currentFilters.bathrooms > 0) count++;
    if ((_currentFilters.amenities?.isNotEmpty) == true) count++;
    if (_currentFilters.instantBook) count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search BNBs'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search bar and filters
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha:0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Search input
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _searchController,
                        label: 'Where do you want to go?',
                        prefixIcon: Icons.search,
                        onChanged: (value) {
                          setState(() {
                            _showSuggestions = value.isNotEmpty;
                          });
                        },
                        onSubmitted: _performSearch,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Filter button
                    Container(
                      decoration: BoxDecoration(
                        color: _getActiveFiltersCount() > 0 
                            ? AppColors.primary 
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _getActiveFiltersCount() > 0 
                              ? AppColors.primary 
                              : AppColors.textSecondary.withValues(alpha:0.3),
                        ),
                      ),
                      child: IconButton(
                        onPressed: _openFilters,
                        icon: Stack(
                          children: [
                            Icon(
                              Icons.tune,
                              color: _getActiveFiltersCount() > 0 
                                  ? Colors.white 
                                  : AppColors.textSecondary,
                            ),
                            if (_getActiveFiltersCount() > 0)
                              Positioned(
                                right: 0,
                                top: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    color: AppColors.error,
                                    shape: BoxShape.circle,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 16,
                                    minHeight: 16,
                                  ),
                                  child: Text(
                                    '${_getActiveFiltersCount()}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                
                // Active filters display
                if (_getActiveFiltersCount() > 0) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${_getActiveFiltersCount()} filter${_getActiveFiltersCount() != 1 ? 's' : ''} applied',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _clearFilters,
                        child: const Text(
                          'Clear all',
                          style: TextStyle(color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          
          // Search suggestions or history
          if (_showSuggestions && _searchController.text.isNotEmpty)
            Container(
              margin: const EdgeInsets.all(16),
              child: SearchSuggestions(
                suggestions: _suggestions
                    .where((s) => s.toLowerCase().contains(_searchController.text.toLowerCase()))
                    .take(5)
                    .toList(),
                onSuggestionTap: (suggestion) {
                  _searchController.text = suggestion;
                  _performSearch(suggestion);
                },
              ),
            )
          else if (_showSuggestions && _searchController.text.isEmpty)
            Container(
              margin: const EdgeInsets.all(16),
              child: SearchHistory(
                history: _searchHistory,
                onHistoryTap: (query) {
                  _searchController.text = query;
                  _performSearch(query);
                },
                onClearHistory: _clearSearchHistory,
              ),
            ),
          
          // Search results
          Expanded(
            child: Consumer<BnbProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading && provider.bnbs.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  );
                }

                if (provider.error != null && provider.bnbs.isEmpty) {
                  return InlineErrorWidget(
                    message: provider.error!,
                    onRetry: () => provider.searchBnbs(_currentFilters.searchQuery ?? ''),
                  );
                }

                if (provider.bnbs.isEmpty) {
                  return EmptyStateWidget(
                    title: 'No BNBs Found',
                    message: 'Try adjusting your search criteria or filters.',
                    icon: Icons.search_off,
                    actionText: 'Clear Filters',
                    onAction: _getActiveFiltersCount() > 0 ? _clearFilters : null,
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.bnbs.length + (provider.isLoading ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= provider.bnbs.length) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                          ),
                        ),
                      );
                    }

                    final bnb = provider.bnbs[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: BnbCard(bnb: bnb),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
