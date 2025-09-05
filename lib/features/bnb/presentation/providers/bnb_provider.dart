import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../../../core/utils/base_provider.dart';
import '../../data/models/bnb.dart';
import '../../data/services/bnb_service.dart';

/// Provider for managing BNB state and operations
class BnbProvider extends BaseProvider {
  final BnbService _bnbService;

  BnbProvider({BnbService? bnbService}) : _bnbService = bnbService ?? BnbService();

  // Current BNBs list
  List<Bnb> _bnbs = [];
  List<Bnb> get bnbs => List.unmodifiable(_bnbs);

  // Featured BNBs
  List<Bnb> _featuredBnbs = [];
  List<Bnb> get featuredBnbs => List.unmodifiable(_featuredBnbs);

  // My BNBs (for owners)
  List<Bnb> _myBnbs = [];
  List<Bnb> get myBnbs => List.unmodifiable(_myBnbs);

  // Managed BNBs (for caretakers)
  List<Bnb> _managedBnbs = [];
  List<Bnb> get managedBnbs => List.unmodifiable(_managedBnbs);

  // Currently selected BNB
  Bnb? _selectedBnb;
  Bnb? get selectedBnb => _selectedBnb;

  // Current filters
  BnbFilters? _currentFilters;
  BnbFilters? get currentFilters => _currentFilters;

  // Pagination info
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalCount = 0;
  bool _hasMorePages = false;

  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalCount => _totalCount;
  bool get hasMorePages => _hasMorePages;

  // Search results
  List<Bnb> _searchResults = [];
  List<Bnb> get searchResults => List.unmodifiable(_searchResults);
  String? _lastSearchQuery;
  String? get lastSearchQuery => _lastSearchQuery;

  @override
  void dispose() {
    _bnbs.clear();
    _featuredBnbs.clear();
    _myBnbs.clear();
    _managedBnbs.clear();
    _searchResults.clear();
    _selectedBnb = null;
    _currentFilters = null;
    super.dispose();
  }

  /// Load BNBs with optional filters
  Future<bool> loadBnbs({
    BnbFilters? filters,
    bool refresh = false,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    try {
      if (refresh) {
        _currentPage = 1;
        _bnbs.clear();
      }

      setLoading(true);
      clearError();

      final response = await _bnbService.getBnbs(
        filters: filters,
        page: _currentPage,
        sortBy: sortBy,
        sortOrder: sortOrder,
      );

      if (refresh) {
        _bnbs = response.data;
      } else {
        _bnbs.addAll(response.data);
      }

      _currentFilters = filters;
      _currentPage = response.currentPage;
      _totalPages = response.lastPage;
      _totalCount = response.total;
      _hasMorePages = response.currentPage < response.lastPage;

      notifyListeners();
      return true;
    } catch (e) {
      setError(_getErrorMessage(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// Load more BNBs (pagination)
  Future<bool> loadMoreBnbs() async {
    if (!_hasMorePages || isLoading) return false;

    try {
      setLoading(true, silent: true);

      final response = await _bnbService.getBnbs(
        filters: _currentFilters,
        page: _currentPage + 1,
      );

      _bnbs.addAll(response.data);
      _currentPage = response.currentPage;
      _hasMorePages = response.currentPage < response.lastPage;

      notifyListeners();
      return true;
    } catch (e) {
      setError(_getErrorMessage(e));
      return false;
    } finally {
      setLoading(false, silent: true);
    }
  }

  /// Load featured BNBs
  Future<bool> loadFeaturedBnbs({int limit = 10}) async {
    try {
      setLoading(true, silent: true);
      clearError();

      final response = await _bnbService.getFeaturedBnbs(limit: limit);
      _featuredBnbs = response.data;

      notifyListeners();
      return true;
    } catch (e) {
      setError(_getErrorMessage(e));
      return false;
    } finally {
      setLoading(false, silent: true);
    }
  }

  /// Get BNB by ID
  Future<bool> getBnbById(int id) async {
    try {
      setLoading(true);
      clearError();

      final response = await _bnbService.getBnbById(id);
      _selectedBnb = response.data;

      notifyListeners();
      return true;
    } catch (e) {
      setError(_getErrorMessage(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// Create a new BNB
  Future<bool> createBnb(BnbRequest request) async {
    try {
      setLoading(true);
      clearError();

      final response = await _bnbService.createBnb(request);
      
      // Add the new BNB to appropriate lists
      _myBnbs.insert(0, response.data);
      
      // If it matches current filters, add to main list
      if (_shouldIncludeInMainList(response.data)) {
        _bnbs.insert(0, response.data);
      }

      notifyListeners();
      return true;
    } catch (e) {
      setError(_getErrorMessage(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// Update an existing BNB
  Future<bool> updateBnb(int id, BnbRequest request) async {
    try {
      setLoading(true);
      clearError();

      final response = await _bnbService.updateBnb(id, request);
      
      // Update the BNB in all relevant lists
      _updateBnbInLists(response.data);
      
      // Update selected BNB if it's the same
      if (_selectedBnb?.id == id) {
        _selectedBnb = response.data;
      }

      notifyListeners();
      return true;
    } catch (e) {
      setError(_getErrorMessage(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// Delete a BNB
  Future<bool> deleteBnb(int id) async {
    try {
      setLoading(true);
      clearError();

      await _bnbService.deleteBnb(id);
      
      // Remove from all lists
      _bnbs.removeWhere((bnb) => bnb.id == id);
      _myBnbs.removeWhere((bnb) => bnb.id == id);
      _managedBnbs.removeWhere((bnb) => bnb.id == id);
      _featuredBnbs.removeWhere((bnb) => bnb.id == id);
      _searchResults.removeWhere((bnb) => bnb.id == id);
      
      // Clear selected BNB if it was deleted
      if (_selectedBnb?.id == id) {
        _selectedBnb = null;
      }

      notifyListeners();
      return true;
    } catch (e) {
      setError(_getErrorMessage(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// Upload images for a BNB
  Future<bool> uploadBnbImages(
    int bnbId,
    List<File> imageFiles, {
    List<String>? captions,
    int? primaryImageIndex,
  }) async {
    try {
      setLoading(true);
      clearError();

      final response = await _bnbService.uploadBnbImages(
        bnbId,
        imageFiles,
        captions: captions,
        primaryImageIndex: primaryImageIndex,
      );

      // Update the BNB with new images
      await getBnbById(bnbId);

      notifyListeners();
      return true;
    } catch (e) {
      setError(_getErrorMessage(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// Load my BNBs (for owners)
  Future<bool> loadMyBnbs({bool refresh = false}) async {
    try {
      if (refresh) _myBnbs.clear();
      
      setLoading(true, silent: !refresh);
      clearError();

      final response = await _bnbService.getMyBnbs();
      _myBnbs = response.data;

      notifyListeners();
      return true;
    } catch (e) {
      setError(_getErrorMessage(e));
      return false;
    } finally {
      setLoading(false, silent: !refresh);
    }
  }

  /// Load managed BNBs (for caretakers)
  Future<bool> loadManagedBnbs({bool refresh = false}) async {
    try {
      if (refresh) _managedBnbs.clear();
      
      setLoading(true, silent: !refresh);
      clearError();

      final response = await _bnbService.getManagedBnbs();
      _managedBnbs = response.data;

      notifyListeners();
      return true;
    } catch (e) {
      setError(_getErrorMessage(e));
      return false;
    } finally {
      setLoading(false, silent: !refresh);
    }
  }

  /// Search BNBs
  Future<bool> searchBnbs(String query, {int limit = 20}) async {
    try {
      setLoading(true);
      clearError();

      final response = await _bnbService.searchBnbs(query, limit: limit);
      _searchResults = response.data;
      _lastSearchQuery = query;

      notifyListeners();
      return true;
    } catch (e) {
      setError(_getErrorMessage(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// Clear search results
  void clearSearch() {
    _searchResults.clear();
    _lastSearchQuery = null;
    notifyListeners();
  }

  /// Toggle BNB status
  Future<bool> toggleBnbStatus(int id) async {
    try {
      setLoading(true, silent: true);
      clearError();

      final response = await _bnbService.toggleBnbStatus(id);
      
      // Update the BNB in all relevant lists
      _updateBnbInLists(response.data);
      
      // Update selected BNB if it's the same
      if (_selectedBnb?.id == id) {
        _selectedBnb = response.data;
      }

      notifyListeners();
      return true;
    } catch (e) {
      setError(_getErrorMessage(e));
      return false;
    } finally {
      setLoading(false, silent: true);
    }
  }

  /// Apply filters and refresh BNBs
  Future<bool> applyFilters(BnbFilters filters) async {
    _currentFilters = filters;
    return await loadBnbs(filters: filters, refresh: true);
  }

  /// Clear filters and reload BNBs
  Future<bool> clearFilters() async {
    _currentFilters = null;
    return await loadBnbs(refresh: true);
  }

  /// Set selected BNB
  void setSelectedBnb(Bnb? bnb) {
    _selectedBnb = bnb;
    notifyListeners();
  }

  /// Get nearby BNBs
  Future<bool> getNearbyBnbs(
    double latitude,
    double longitude, {
    double radiusKm = 10.0,
    int limit = 20,
  }) async {
    try {
      setLoading(true);
      clearError();

      final response = await _bnbService.getNearbyBnbs(
        latitude,
        longitude,
        radiusKm: radiusKm,
        limit: limit,
      );

      _bnbs = response.data;
      notifyListeners();
      return true;
    } catch (e) {
      setError(_getErrorMessage(e));
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// Helper methods

  /// Update BNB in all relevant lists
  void _updateBnbInLists(Bnb updatedBnb) {
    final id = updatedBnb.id;
    
    // Update in main list
    final mainIndex = _bnbs.indexWhere((bnb) => bnb.id == id);
    if (mainIndex != -1) {
      _bnbs[mainIndex] = updatedBnb;
    }
    
    // Update in my BNBs
    final myIndex = _myBnbs.indexWhere((bnb) => bnb.id == id);
    if (myIndex != -1) {
      _myBnbs[myIndex] = updatedBnb;
    }
    
    // Update in managed BNBs
    final managedIndex = _managedBnbs.indexWhere((bnb) => bnb.id == id);
    if (managedIndex != -1) {
      _managedBnbs[managedIndex] = updatedBnb;
    }
    
    // Update in featured BNBs
    final featuredIndex = _featuredBnbs.indexWhere((bnb) => bnb.id == id);
    if (featuredIndex != -1) {
      _featuredBnbs[featuredIndex] = updatedBnb;
    }
    
    // Update in search results
    final searchIndex = _searchResults.indexWhere((bnb) => bnb.id == id);
    if (searchIndex != -1) {
      _searchResults[searchIndex] = updatedBnb;
    }
  }

  /// Check if BNB should be included in main list based on current filters
  bool _shouldIncludeInMainList(Bnb bnb) {
    if (_currentFilters == null) return true;
    
    final filters = _currentFilters!;
    
    // Check location filters
    if (filters.city != null && bnb.city.toLowerCase() != filters.city!.toLowerCase()) {
      return false;
    }
    if (filters.state != null && bnb.state.toLowerCase() != filters.state!.toLowerCase()) {
      return false;
    }
    if (filters.country != null && bnb.country.toLowerCase() != filters.country!.toLowerCase()) {
      return false;
    }
    
    // Check price filters
    if (filters.minPrice != null && bnb.pricePerNight < filters.minPrice!) {
      return false;
    }
    if (filters.maxPrice != null && bnb.pricePerNight > filters.maxPrice!) {
      return false;
    }
    
    // Check capacity filters
    if (filters.minGuests != null && bnb.maxGuests < filters.minGuests!) {
      return false;
    }
    if (filters.minBedrooms != null && bnb.bedrooms < filters.minBedrooms!) {
      return false;
    }
    if (filters.minBathrooms != null && bnb.bathrooms < filters.minBathrooms!) {
      return false;
    }
    
    // Check amenities
    if (filters.amenities != null && filters.amenities!.isNotEmpty) {
      final hasAllAmenities = filters.amenities!.every(
        (amenity) => bnb.amenities.contains(amenity),
      );
      if (!hasAllAmenities) return false;
    }
    
    // Check instant booking
    if (filters.instantBooking != null && bnb.instantBooking != filters.instantBooking!) {
      return false;
    }
    
    // Check featured
    if (filters.isFeatured != null && bnb.isFeatured != filters.isFeatured!) {
      return false;
    }
    
    return true;
  }

  /// Get error message from exception
  String _getErrorMessage(dynamic error) {
    if (error.toString().contains('No internet connection')) {
      return 'No internet connection. Please check your network.';
    } else if (error.toString().contains('timeout')) {
      return 'Request timeout. Please try again.';
    } else if (error.toString().contains('Unauthorized')) {
      return 'You are not authorized to perform this action.';
    } else {
      return error.toString().replaceAll('Exception: ', '');
    }
  }
}