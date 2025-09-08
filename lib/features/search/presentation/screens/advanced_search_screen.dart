import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/search_provider.dart';
import '../../data/models/search.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/search_filters_widget.dart';
import '../widgets/search_results_widget.dart';
import '../widgets/search_suggestions_widget.dart';
import '../widgets/search_history_widget.dart';
import '../widgets/search_popular_widget.dart';

class AdvancedSearchScreen extends StatefulWidget {
  final String? initialQuery;
  final SearchCriteria? initialCriteria;

  const AdvancedSearchScreen({
    super.key,
    this.initialQuery,
    this.initialCriteria,
  });

  @override
  State<AdvancedSearchScreen> createState() => _AdvancedSearchScreenState();
}

class _AdvancedSearchScreenState extends State<AdvancedSearchScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController _searchController;
  late FocusNode _searchFocusNode;
  
  bool _showFilters = false;
  bool _isSearchFocused = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController = TextEditingController(text: widget.initialQuery);
    _searchFocusNode = FocusNode();
    
    _searchFocusNode.addListener(() {
      setState(() {
        _isSearchFocused = _searchFocusNode.hasFocus;
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<SearchProvider>();
      provider.initialize();
      
      if (widget.initialCriteria != null) {
        provider.updateCriteria(widget.initialCriteria!);
        provider.searchProperties();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Properties'),
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
        actions: [
          IconButton(
            icon: Icon(_showFilters ? Icons.filter_list_off : Icons.filter_list),
            onPressed: () {
              setState(() {
                _showFilters = !_showFilters;
              });
            },
          ),
          Consumer<SearchProvider>(
            builder: (context, provider, child) {
              if (!provider.hasActiveFilters) return const SizedBox.shrink();
              
              return IconButton(
                icon: const Icon(Icons.clear_all),
                onPressed: () {
                  provider.clearSearch();
                  _searchController.clear();
                },
                tooltip: 'Clear all filters',
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(_showFilters ? 120 : 60),
          child: Column(
            children: [
              // Search Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: SearchBarWidget(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  onSubmitted: _handleSearch,
                  onChanged: _handleSearchTextChanged,
                ),
              ),
              
              // Filters
              if (_showFilters)
                Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SearchFiltersWidget(
                    onFiltersChanged: _handleFiltersChanged,
                  ),
                ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          // Active Filters Indicator
          Consumer<SearchProvider>(
            builder: (context, provider, child) {
              if (!provider.hasActiveFilters) return const SizedBox.shrink();
              
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  border: Border(
                    bottom: BorderSide(
                      color: Theme.of(context).dividerColor,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.filter_list,
                      size: 16,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${provider.activeFilterCount} filters active',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        provider.clearSearch();
                        _searchController.clear();
                      },
                      child: const Text('Clear All'),
                    ),
                  ],
                ),
              );
            },
          ),
          
          // Content
          Expanded(
            child: _isSearchFocused || _searchController.text.isNotEmpty
                ? _buildSearchContent()
                : _buildDefaultContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchContent() {
    return Consumer<SearchProvider>(
      builder: (context, provider, child) {
        if (_searchController.text.isNotEmpty && !provider.isSearching) {
          if (provider.hasSearchResults) {
            return SearchResultsWidget(
              results: provider.searchResults,
              onLoadMore: provider.hasMoreResults ? _loadMoreResults : null,
            );
          } else if (provider.hasError) {
            return _buildErrorState();
          } else {
            return _buildEmptyState();
          }
        }
        
        if (provider.isLoadingSuggestions) {
          return const Center(child: CircularProgressIndicator());
        }
        
        return SearchSuggestionsWidget(
          query: _searchController.text,
          suggestions: provider.suggestions,
          recentQueries: provider.recentQueries,
          onSuggestionTap: _handleSuggestionTap,
        );
      },
    );
  }

  Widget _buildDefaultContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tab Bar
          TabBar(
            controller: _tabController,
            labelColor: Theme.of(context).colorScheme.primary,
            unselectedLabelColor: Theme.of(context).textTheme.bodyMedium?.color,
            indicatorColor: Theme.of(context).colorScheme.primary,
            tabs: const [
              Tab(text: 'Popular'),
              Tab(text: 'History'),
              Tab(text: 'Saved'),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Tab Content
          SizedBox(
            height: 400,
            child: TabBarView(
              controller: _tabController,
              children: [
                SearchPopularWidget(
                  onSearchTap: _handlePopularSearchTap,
                ),
                SearchHistoryWidget(
                  onHistoryTap: _handleHistoryTap,
                  onHistoryDelete: _handleHistoryDelete,
                ),
                _buildSavedSearches(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedSearches() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bookmark_border,
            size: 64,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Text(
            'No saved searches yet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Save your favorite searches for quick access',
            style: TextStyle(
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Consumer<SearchProvider>(
      builder: (context, provider, child) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.grey,
              ),
              const SizedBox(height: 16),
              const Text(
                'Something went wrong',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                provider.error ?? 'Please try again',
                style: const TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  provider.clearError();
                  _handleSearch(_searchController.text);
                },
                child: const Text('Try Again'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Text(
            'No properties found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Try adjusting your search criteria',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  void _handleSearch(String query) {
    final provider = context.read<SearchProvider>();
    final currentCriteria = provider.currentCriteria;
    
    final newCriteria = currentCriteria.copyWith(query: query);
    provider.searchProperties(criteria: newCriteria);
    
    _searchFocusNode.unfocus();
  }

  void _handleSearchTextChanged(String query) {
    final provider = context.read<SearchProvider>();
    provider.getSearchSuggestions(query);
  }

  void _handleFiltersChanged(SearchCriteria criteria) {
    final provider = context.read<SearchProvider>();
    provider.updateCriteria(criteria);
    
    if (!criteria.isEmpty) {
      provider.searchProperties();
    }
  }

  void _handleSuggestionTap(SearchSuggestion suggestion) {
    final provider = context.read<SearchProvider>();
    provider.applySearchSuggestion(suggestion);
    _searchFocusNode.unfocus();
  }

  void _handlePopularSearchTap(SearchSuggestion search) {
    _searchController.text = search.title;
    _handleSearch(search.title);
  }

  void _handleHistoryTap(SearchHistoryItem history) {
    final provider = context.read<SearchProvider>();
    provider.applySearchHistory(history);
    _searchFocusNode.unfocus();
  }

  void _handleHistoryDelete(SearchHistoryItem history) {
    final provider = context.read<SearchProvider>();
    provider.deleteSearchHistoryItem(history.id);
  }

  void _loadMoreResults() {
    final provider = context.read<SearchProvider>();
    provider.searchProperties(loadMore: true);
  }
}