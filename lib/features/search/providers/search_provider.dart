import 'package:flutter/foundation.dart';
import '../data/models/search.dart';
import '../data/services/search_service.dart';
import '../../bnb/data/models/bnb.dart';

class SearchProvider extends ChangeNotifier {
  final SearchService _searchService;

  SearchProvider({SearchService? searchService})
      : _searchService = searchService ?? SearchService();

  // Current search state
  SearchCriteria _currentCriteria = const SearchCriteria();
  List<Bnb> _searchResults = [];
  List<SearchSuggestion> _suggestions = [];
  List<SearchSuggestion> _popularSearches = [];
  List<SearchHistoryItem> _searchHistory = [];
  List<String> _locationSuggestions = [];
  List<AmenityType> _availableAmenities = [];
  List<PropertyType> _availablePropertyTypes = [];

  // Loading states
  bool _isSearching = false;
  bool _isLoadingSuggestions = false;
  bool _isLoadingHistory = false;
  bool _isLoadingPopular = false;
  bool _hasMoreResults = true;

  // Pagination
  int _currentPage = 1;
  int _totalResults = 0;

  // Error state
  String? _error;

  // Recent searches (local storage)
  final List<String> _recentQueries = [];

  // Getters
  SearchCriteria get currentCriteria => _currentCriteria;
  List<Bnb> get searchResults => _searchResults;
  List<SearchSuggestion> get suggestions => _suggestions;
  List<SearchSuggestion> get popularSearches => _popularSearches;
  List<SearchHistoryItem> get searchHistory => _searchHistory;
  List<String> get locationSuggestions => _locationSuggestions;
  List<AmenityType> get availableAmenities => _availableAmenities;
  List<PropertyType> get availablePropertyTypes => _availablePropertyTypes;
  List<String> get recentQueries => _recentQueries.take(10).toList();

  bool get isSearching => _isSearching;
  bool get isLoadingSuggestions => _isLoadingSuggestions;
  bool get isLoadingHistory => _isLoadingHistory;
  bool get isLoadingPopular => _isLoadingPopular;
  bool get hasMoreResults => _hasMoreResults;
  bool get hasError => _error != null;
  String? get error => _error;
  int get totalResults => _totalResults;
  int get currentPage => _currentPage;

  bool get hasSearchResults => _searchResults.isNotEmpty;
  bool get hasActiveFilters => !_currentCriteria.isEmpty;
  int get activeFilterCount => _currentCriteria.activeFilterCount;

  /// Search properties with current criteria
  Future<void> searchProperties({
    SearchCriteria? criteria,
    bool loadMore = false,
  }) async {
    try {
      if (!loadMore) {
        _isSearching = true;
        _currentPage = 1;
        _searchResults.clear();
        _error = null;
      }

      if (criteria != null) {
        _currentCriteria = criteria;
      }

      notifyListeners();

      final results = await _searchService.searchProperties(
        criteria: _currentCriteria,
        page: _currentPage,
        limit: 20,
      );

      if (loadMore) {
        _searchResults.addAll(results);
      } else {
        _searchResults = results;
        _totalResults = results.length; // TODO: Get from API response
      }

      _hasMoreResults = results.length == 20; // Assume more if we got full page
      _currentPage++;

      // Add to recent queries if it's a text search
      if (_currentCriteria.query?.isNotEmpty == true) {
        _addToRecentQueries(_currentCriteria.query!);
      }

      // Save to search history if significant search
      if (!_currentCriteria.isEmpty && !loadMore) {
        await _saveToSearchHistory();
      }
    } catch (e) {
      _error = e.toString();
      if (kDebugMode) {
        print('Search error: $e');
      }
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  /// Update search criteria
  void updateCriteria(SearchCriteria criteria) {
    _currentCriteria = criteria;
    notifyListeners();
  }

  /// Clear current search
  void clearSearch() {
    _currentCriteria = const SearchCriteria();
    _searchResults.clear();
    _currentPage = 1;
    _totalResults = 0;
    _hasMoreResults = true;
    _error = null;
    notifyListeners();
  }

  /// Get search suggestions
  Future<void> getSearchSuggestions(String query) async {
    if (query.isEmpty) {
      _suggestions.clear();
      notifyListeners();
      return;
    }

    try {
      _isLoadingSuggestions = true;
      notifyListeners();

      _suggestions = await _searchService.getSearchSuggestions(
        query: query,
        limit: 10,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error loading suggestions: $e');
      }
      _suggestions.clear();
    } finally {
      _isLoadingSuggestions = false;
      notifyListeners();
    }
  }

  /// Get popular searches
  Future<void> loadPopularSearches() async {
    try {
      _isLoadingPopular = true;
      notifyListeners();

      _popularSearches = await _searchService.getPopularSearches(limit: 10);
    } catch (e) {
      if (kDebugMode) {
        print('Error loading popular searches: $e');
      }
      _popularSearches.clear();
    } finally {
      _isLoadingPopular = false;
      notifyListeners();
    }
  }

  /// Get search history
  Future<void> loadSearchHistory() async {
    try {
      _isLoadingHistory = true;
      notifyListeners();

      _searchHistory = await _searchService.getSearchHistory(limit: 20);
    } catch (e) {
      if (kDebugMode) {
        print('Error loading search history: $e');
      }
      _searchHistory.clear();
    } finally {
      _isLoadingHistory = false;
      notifyListeners();
    }
  }

  /// Delete search history item
  Future<void> deleteSearchHistoryItem(int historyId) async {
    try {
      await _searchService.deleteSearchHistory(historyId);
      _searchHistory.removeWhere((item) => item.id == historyId);
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting search history: $e');
      }
    }
  }

  /// Clear all search history
  Future<void> clearSearchHistory() async {
    try {
      await _searchService.clearSearchHistory();
      _searchHistory.clear();
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing search history: $e');
      }
    }
  }

  /// Get location suggestions
  Future<void> getLocationSuggestions(String query) async {
    if (query.isEmpty) {
      _locationSuggestions.clear();
      notifyListeners();
      return;
    }

    try {
      _locationSuggestions = await _searchService.getLocationSuggestions(
        query: query,
        limit: 5,
      );
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading location suggestions: $e');
      }
      _locationSuggestions.clear();
      notifyListeners();
    }
  }

  /// Load available amenities
  Future<void> loadAvailableAmenities() async {
    try {
      _availableAmenities = await _searchService.getAvailableAmenities();
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading amenities: $e');
      }
      _availableAmenities = AmenityType.values;
      notifyListeners();
    }
  }

  /// Load available property types
  Future<void> loadAvailablePropertyTypes() async {
    try {
      _availablePropertyTypes = await _searchService.getAvailablePropertyTypes();
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading property types: $e');
      }
      _availablePropertyTypes = PropertyType.values;
      notifyListeners();
    }
  }

  /// Apply search from suggestion
  Future<void> applySearchSuggestion(SearchSuggestion suggestion) async {
    SearchCriteria newCriteria;
    
    switch (suggestion.type) {
      case SearchSuggestionType.location:
        newCriteria = _currentCriteria.copyWith(
          location: suggestion.title,
          query: null, // Clear text query when selecting location
        );
        break;
      case SearchSuggestionType.property:
        newCriteria = _currentCriteria.copyWith(
          query: suggestion.title,
        );
        break;
      case SearchSuggestionType.amenity:
        final currentAmenities = _currentCriteria.amenities ?? [];
        final newAmenities = [...currentAmenities];
        if (!newAmenities.contains(suggestion.id)) {
          newAmenities.add(suggestion.id);
        }
        newCriteria = _currentCriteria.copyWith(amenities: newAmenities);
        break;
      case SearchSuggestionType.recent:
        newCriteria = _currentCriteria.copyWith(query: suggestion.title);
        break;
    }

    await searchProperties(criteria: newCriteria);
  }

  /// Apply search from history
  Future<void> applySearchHistory(SearchHistoryItem historyItem) async {
    await searchProperties(criteria: historyItem.criteria);
  }

  /// Add query to recent searches
  void _addToRecentQueries(String query) {
    _recentQueries.remove(query); // Remove if already exists
    _recentQueries.insert(0, query); // Add to beginning
    if (_recentQueries.length > 20) {
      _recentQueries.removeRange(20, _recentQueries.length);
    }
  }

  /// Save current search to history
  Future<void> _saveToSearchHistory() async {
    try {
      String title = _generateSearchTitle();
      await _searchService.saveSearchHistory(
        title: title,
        criteria: _currentCriteria,
        resultCount: _searchResults.length,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error saving search history: $e');
      }
    }
  }

  /// Generate a title for the search based on criteria
  String _generateSearchTitle() {
    if (_currentCriteria.query?.isNotEmpty == true) {
      return _currentCriteria.query!;
    }
    
    if (_currentCriteria.location?.isNotEmpty == true) {
      return _currentCriteria.location!;
    }
    
    final filters = <String>[];
    
    if (_currentCriteria.guests != null) {
      filters.add('${_currentCriteria.guests} guests');
    }
    
    if (_currentCriteria.bedrooms != null) {
      filters.add('${_currentCriteria.bedrooms} bedrooms');
    }
    
    if (_currentCriteria.minPrice != null || _currentCriteria.maxPrice != null) {
      if (_currentCriteria.minPrice != null && _currentCriteria.maxPrice != null) {
        filters.add('\$${_currentCriteria.minPrice!.toInt()}-\$${_currentCriteria.maxPrice!.toInt()}');
      } else if (_currentCriteria.minPrice != null) {
        filters.add('From \$${_currentCriteria.minPrice!.toInt()}');
      } else {
        filters.add('Up to \$${_currentCriteria.maxPrice!.toInt()}');
      }
    }
    
    if (filters.isNotEmpty) {
      return filters.join(', ');
    }
    
    return 'Advanced Search';
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Initialize provider data
  Future<void> initialize() async {
    await Future.wait([
      loadPopularSearches(),
      loadSearchHistory(),
      loadAvailableAmenities(),
      loadAvailablePropertyTypes(),
    ]);
  }

  @override
  void dispose() {
    _searchService.dispose();
    super.dispose();
  }
}