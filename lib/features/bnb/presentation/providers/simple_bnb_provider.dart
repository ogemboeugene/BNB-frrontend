import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import '../../data/models/simple_bnb.dart';
import '../../data/models/simple_bnb_request.dart';
import '../../data/services/simple_bnb_service.dart';

/// Provider for managing BNB state and operations
class SimpleBnbProvider with ChangeNotifier {
  final SimpleBnbService _bnbService = SimpleBnbService.instance;
  final Logger _logger = Logger();

  // Loading states
  bool _isLoading = false;
  bool _isCreating = false;
  bool _isUpdating = false;
  bool _isDeleting = false;
  bool _isFeaturedLoading = false;

  // Data states
  List<SimpleBnb> _bnbs = [];
  List<SimpleBnb> _featuredBnbs = [];
  SimpleBnb? _selectedBnb;
  Map<String, dynamic>? _paginationMeta;

  // Filter states
  int _currentPage = 1;
  final int _perPage = 15;
  bool? _availabilityFilter;
  String? _locationFilter;
  double? _minPriceFilter;
  double? _maxPriceFilter;
  String? _nameFilter;
  String _sortBy = 'created_at';
  String _sortDirection = 'desc';

  // Error states
  String? _error;
  List<String>? _validationErrors;

  // Getters
  bool get isLoading => _isLoading;
  bool get isCreating => _isCreating;
  bool get isUpdating => _isUpdating;
  bool get isDeleting => _isDeleting;
  bool get isFeaturedLoading => _isFeaturedLoading;
  bool get hasError => _error != null;

  List<SimpleBnb> get bnbs => _bnbs;
  List<SimpleBnb> get featuredBnbs => _featuredBnbs;
  SimpleBnb? get selectedBnb => _selectedBnb;
  Map<String, dynamic>? get paginationMeta => _paginationMeta;
  
  int get currentPage => _currentPage;
  bool? get availabilityFilter => _availabilityFilter;
  String? get locationFilter => _locationFilter;
  double? get minPriceFilter => _minPriceFilter;
  double? get maxPriceFilter => _maxPriceFilter;
  String? get nameFilter => _nameFilter;
  String get sortBy => _sortBy;
  String get sortDirection => _sortDirection;

  String? get error => _error;
  List<String>? get validationErrors => _validationErrors;

  bool get hasNextPage => 
      _paginationMeta != null && 
      (_paginationMeta!['current_page'] as int) < (_paginationMeta!['last_page'] as int);

  bool get hasPreviousPage => 
      _paginationMeta != null && 
      (_paginationMeta!['current_page'] as int) > 1;

  /// Initialize the provider
  Future<void> init() async {
    await _bnbService.init();
    await loadBnbs();
    await loadFeaturedBnbs();
  }

  /// Load BNBs with current filters and pagination
  Future<void> loadBnbs({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _bnbs.clear();
    }

    _setLoading(true);
    _clearErrors();

    try {
      final response = await _bnbService.getBnbs(
        page: _currentPage,
        perPage: _perPage,
        availability: _availabilityFilter,
        location: _locationFilter,
        minPrice: _minPriceFilter,
        maxPrice: _maxPriceFilter,
        name: _nameFilter,
        sortBy: _sortBy,
        sortDirection: _sortDirection,
      );

      if (response.isSuccess && response.data != null) {
        if (refresh || _currentPage == 1) {
          _bnbs = response.data!.data;
        } else {
          _bnbs.addAll(response.data!.data);
        }
        _paginationMeta = response.data!.meta;
        _logger.d('Loaded ${_bnbs.length} BNBs');
      } else {
        _setError(response.message ?? 'Failed to load BNBs');
        if (response.errors != null) {
          _validationErrors = response.errors;
        }
      }
    } catch (e) {
      _logger.e('Error loading BNBs: $e');
      _setError('An unexpected error occurred while loading BNBs');
    } finally {
      _setLoading(false);
    }
  }

  /// Load next page of BNBs
  Future<void> loadNextPage() async {
    if (!hasNextPage || _isLoading) return;

    _currentPage++;
    await loadBnbs();
  }

  /// Load previous page of BNBs
  Future<void> loadPreviousPage() async {
    if (!hasPreviousPage || _isLoading) return;

    _currentPage--;
    await loadBnbs();
  }

  /// Load featured BNBs
  Future<void> loadFeaturedBnbs() async {
    _isFeaturedLoading = true;
    notifyListeners();

    try {
      final response = await _bnbService.getFeaturedBnbs();

      if (response.isSuccess && response.data != null) {
        _featuredBnbs = response.data!;
        _logger.d('Loaded ${_featuredBnbs.length} featured BNBs');
      } else {
        _logger.w('Failed to load featured BNBs: ${response.message}');
        // Don't set error for featured BNBs as it's not critical
      }
    } catch (e) {
      _logger.e('Error loading featured BNBs: $e');
    } finally {
      _isFeaturedLoading = false;
      notifyListeners();
    }
  }

  /// Get a specific BNB by ID
  Future<SimpleBnb?> getBnbById(int id) async {
    _clearErrors();

    try {
      final response = await _bnbService.getBnbById(id);

      if (response.isSuccess && response.data != null) {
        _selectedBnb = response.data!;
        notifyListeners();
        return response.data!;
      } else {
        _setError(response.message ?? 'Failed to load BNB');
        return null;
      }
    } catch (e) {
      _logger.e('Error loading BNB $id: $e');
      _setError('An unexpected error occurred while loading BNB');
      return null;
    }
  }

  /// Create a new BNB
  Future<bool> createBnb(SimpleBnbRequest request) async {
    _isCreating = true;
    _clearErrors();
    notifyListeners();

    try {
      final response = await _bnbService.createBnb(request);

      if (response.isSuccess && response.data != null) {
        // Add the new BNB to the list
        _bnbs.insert(0, response.data!);
        _logger.d('Created BNB: ${response.data!.name}');
        notifyListeners();
        return true;
      } else {
        _setError(response.message ?? 'Failed to create BNB');
        if (response.errors != null) {
          _validationErrors = response.errors;
        }
        return false;
      }
    } catch (e) {
      _logger.e('Error creating BNB: $e');
      _setError('An unexpected error occurred while creating BNB');
      return false;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  /// Update an existing BNB
  Future<bool> updateBnb(int id, SimpleBnbRequest request) async {
    _isUpdating = true;
    _clearErrors();
    notifyListeners();

    try {
      final response = await _bnbService.updateBnb(id, request);

      if (response.isSuccess && response.data != null) {
        // Update the BNB in the list
        final index = _bnbs.indexWhere((bnb) => bnb.id == id);
        if (index != -1) {
          _bnbs[index] = response.data!;
        }
        
        // Update selected BNB if it's the same one
        if (_selectedBnb?.id == id) {
          _selectedBnb = response.data!;
        }

        _logger.d('Updated BNB: ${response.data!.name}');
        notifyListeners();
        return true;
      } else {
        _setError(response.message ?? 'Failed to update BNB');
        if (response.errors != null) {
          _validationErrors = response.errors;
        }
        return false;
      }
    } catch (e) {
      _logger.e('Error updating BNB $id: $e');
      _setError('An unexpected error occurred while updating BNB');
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  /// Delete a BNB
  Future<bool> deleteBnb(int id) async {
    _isDeleting = true;
    _clearErrors();
    notifyListeners();

    try {
      final response = await _bnbService.deleteBnb(id);

      if (response.isSuccess) {
        // Remove the BNB from the list
        _bnbs.removeWhere((bnb) => bnb.id == id);
        
        // Clear selected BNB if it's the same one
        if (_selectedBnb?.id == id) {
          _selectedBnb = null;
        }

        _logger.d('Deleted BNB $id');
        notifyListeners();
        return true;
      } else {
        _setError(response.message ?? 'Failed to delete BNB');
        return false;
      }
    } catch (e) {
      _logger.e('Error deleting BNB $id: $e');
      _setError('An unexpected error occurred while deleting BNB');
      return false;
    } finally {
      _isDeleting = false;
      notifyListeners();
    }
  }

  /// Set filters and reload BNBs
  Future<void> setFilters({
    bool? availability,
    String? location,
    double? minPrice,
    double? maxPrice,
    String? name,
  }) async {
    _availabilityFilter = availability;
    _locationFilter = location;
    _minPriceFilter = minPrice;
    _maxPriceFilter = maxPrice;
    _nameFilter = name;

    await loadBnbs(refresh: true);
  }

  /// Set sorting and reload BNBs
  Future<void> setSorting({
    required String sortBy,
    required String sortDirection,
  }) async {
    _sortBy = sortBy;
    _sortDirection = sortDirection;

    await loadBnbs(refresh: true);
  }

  /// Clear all filters
  Future<void> clearFilters() async {
    _availabilityFilter = null;
    _locationFilter = null;
    _minPriceFilter = null;
    _maxPriceFilter = null;
    _nameFilter = null;

    await loadBnbs(refresh: true);
  }

  /// Clear selected BNB
  void clearSelectedBnb() {
    _selectedBnb = null;
    notifyListeners();
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set error message
  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  /// Clear all errors
  void _clearErrors() {
    _error = null;
    _validationErrors = null;
  }

  /// Clear error manually
  void clearError() {
    _clearErrors();
    notifyListeners();
  }

  /// Refresh all data
  Future<void> refresh() async {
    await Future.wait([
      loadBnbs(refresh: true),
      loadFeaturedBnbs(),
    ]);
  }
}