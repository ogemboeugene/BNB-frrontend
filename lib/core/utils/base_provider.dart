import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Base provider class with common state management functionality
abstract class BaseProvider extends ChangeNotifier {
  final Logger _logger = Logger();
  
  bool _isLoading = false;
  String? _errorMessage;
  bool _isDisposed = false;

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;

  /// Set loading state
  @protected
  void setLoading(bool loading) {
    if (_isDisposed) return;
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }

  /// Set error message
  @protected
  void setError(String message) {
    if (_isDisposed) return;
    _errorMessage = message;
    _logger.e('${runtimeType} error: $message');
    notifyListeners();
  }

  /// Clear error message
  @protected
  void clearError() {
    if (_isDisposed) return;
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  /// Safe notify listeners with disposal check
  @override
  void notifyListeners() {
    if (!_isDisposed) {
      super.notifyListeners();
    }
  }

  /// Handle async operations with error handling
  @protected
  Future<T?> handleAsync<T>(
    Future<T> operation, {
    String? errorMessage,
    bool showLoading = true,
  }) async {
    if (showLoading) setLoading(true);
    clearError();

    try {
      final result = await operation;
      return result;
    } catch (e) {
      _logger.e('${runtimeType} async operation failed: $e');
      setError(errorMessage ?? 'An error occurred');
      return null;
    } finally {
      if (showLoading) setLoading(false);
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _logger.d('${runtimeType} disposed');
    super.dispose();
  }
}

/// Pagination mixin for providers that handle paginated data
mixin PaginationMixin<T> on BaseProvider {
  List<T> _items = [];
  int _currentPage = 1;
  bool _hasMorePages = true;
  bool _isLoadingMore = false;
  
  // Getters
  List<T> get items => List.unmodifiable(_items);
  int get currentPage => _currentPage;
  bool get hasMorePages => _hasMorePages;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasItems => _items.isNotEmpty;
  int get itemCount => _items.length;

  /// Load first page of data
  Future<void> loadFirstPage();

  /// Load next page of data
  Future<void> loadNextPage();

  /// Refresh all data
  Future<void> refresh() async {
    _currentPage = 1;
    _hasMorePages = true;
    _items.clear();
    notifyListeners();
    await loadFirstPage();
  }

  /// Set loading more state
  @protected
  void setLoadingMore(bool loading) {
    if (_isLoadingMore != loading) {
      _isLoadingMore = loading;
      notifyListeners();
    }
  }

  /// Update pagination state
  @protected
  void updatePaginationState(List<T> newItems, bool hasMore, int page) {
    if (page == 1) {
      _items = newItems;
    } else {
      _items.addAll(newItems);
    }
    _currentPage = page;
    _hasMorePages = hasMore;
    notifyListeners();
  }

  /// Clear all items
  @protected
  void clearItems() {
    _items.clear();
    _currentPage = 1;
    _hasMorePages = true;
    notifyListeners();
  }

  /// Add item to list
  @protected
  void addItem(T item) {
    _items.add(item);
    notifyListeners();
  }

  /// Update item in list
  @protected
  void updateItem(T item, bool Function(T) predicate) {
    final index = _items.indexWhere(predicate);
    if (index != -1) {
      _items[index] = item;
      notifyListeners();
    }
  }

  /// Remove item from list
  @protected
  void removeItem(bool Function(T) predicate) {
    _items.removeWhere(predicate);
    notifyListeners();
  }
}

/// Search mixin for providers that support search functionality
mixin SearchMixin on BaseProvider {
  String _searchQuery = '';
  bool _isSearching = false;

  // Getters
  String get searchQuery => _searchQuery;
  bool get isSearching => _isSearching;
  bool get hasSearchQuery => _searchQuery.isNotEmpty;

  /// Set search query
  void setSearchQuery(String query) {
    if (_searchQuery != query) {
      _searchQuery = query;
      _isSearching = query.isNotEmpty;
      notifyListeners();
      onSearchQueryChanged(query);
    }
  }

  /// Clear search query
  void clearSearch() {
    setSearchQuery('');
  }

  /// Called when search query changes - override in implementing classes
  @protected
  void onSearchQueryChanged(String query) {}
}