import 'package:flutter/foundation.dart';
import '../../data/models/bnb.dart';
import '../../data/models/featured_bnb.dart';
import '../../data/services/bnb_service.dart';
import '../../../../models/pagination.dart';
import '../../../../utils/error_handler.dart';

class BnbProvider with ChangeNotifier {
  final BnbService _bnbService = BnbService();
  
  List<Bnb> _bnbs = [];
  List<FeaturedBnb> _featuredBnbs = [];
  bool _isLoading = false;
  bool _isFeaturedLoading = false;
  String? _error;
  String? _featuredError;
  PaginationMeta? _paginationMeta;

  // Getters
  List<Bnb> get bnbs => _bnbs;
  List<FeaturedBnb> get featuredBnbs => _featuredBnbs;
  bool get isLoading => _isLoading;
  bool get isFeaturedLoading => _isFeaturedLoading;
  String? get error => _error;
  String? get featuredError => _featuredError;
  bool get hasError => _error != null;
  String? get errorMessage => _error;

  // Pagination getters
  bool get hasMorePages => _paginationMeta?.hasNextPage ?? false;
  int get currentPage => _paginationMeta?.currentPage ?? 1;
  int get totalPages => _paginationMeta?.lastPage ?? 1;
  int get totalCount => _paginationMeta?.total ?? 0;

  // Legacy getters for compatibility (converted to Bnb type)
  List<Bnb> get myBnbs => _bnbs; // For now, return all BNBs since Bnb model doesn't have isOwned
  List<Bnb> get featuredBnbsLegacy => _bnbs.where((bnb) => bnb.isFeatured).toList();
  List<Bnb> get managedBnbs => _bnbs;
  List<Bnb> get searchResults => _bnbs; // Return Bnb list for compatibility

  // Load BNBs
  Future<void> loadBNBs({
    int page = 1,
    bool clearExisting = true,
    BnbFilters? filters,
  }) async {
    if (page == 1 && clearExisting) {
      _bnbs.clear();
    }

    _setLoading(true);
    _clearError();

    try {
      final response = await _bnbService.getBnbs(
        filters: filters,
        page: page,
      );

      if (clearExisting || page == 1) {
        _bnbs = response.data ?? [];
      } else {
        _bnbs.addAll(response.data ?? []);
      }
      
      // Create a simple PaginationMeta since the response doesn't have one
      _paginationMeta = PaginationMeta(
        currentPage: page,
        lastPage: page,
        perPage: 20,
        total: response.data?.length ?? 0,
      );
    } catch (error) {
      _setError(ErrorHandler.getErrorMessage(error));
    } finally {
      _setLoading(false);
    }
  }

  // Legacy compatibility method
  Future<void> loadBnbs({bool refresh = false}) async {
    await loadBNBs(clearExisting: refresh);
  }

  // Legacy compatibility method 
  Future<void> loadMoreBnbs() async {
    await loadMore();
  }

  // Create BNB
  Future<bool> createBNB(Map<String, dynamic> bnbData) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _bnbService.createBnb(bnbData);
      if (response.data != null) {
        _bnbs.insert(0, response.data!);
      }
      notifyListeners();
      return true;
    } catch (error) {
      _setError(ErrorHandler.getErrorMessage(error));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update BNB
  Future<bool> updateBNB(int id, Map<String, dynamic> bnbData) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _bnbService.updateBnb(id, bnbData);
      final index = _bnbs.indexWhere((bnb) => bnb.id == id);
      if (index != -1 && response.data != null) {
        _bnbs[index] = response.data!;
        notifyListeners();
      }
      
      return true;
    } catch (error) {
      _setError(ErrorHandler.getErrorMessage(error));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Delete BNB
  Future<bool> deleteBNB(int id) async {
    _setLoading(true);
    _clearError();

    try {
      await _bnbService.deleteBnb(id);
      _bnbs.removeWhere((bnb) => bnb.id == id);
      notifyListeners();
      return true;
    } catch (error) {
      _setError(ErrorHandler.getErrorMessage(error));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Load more (for pagination)
  Future<void> loadMore() async {
    if (hasMorePages && !_isLoading) {
      await loadBNBs(
        page: _paginationMeta!.nextPage,
        clearExisting: false,
      );
    }
  }

  // Search BNBs
  Future<void> searchBnbs(String query) async {
    final filters = BnbFilters(city: query);
    await loadBNBs(
      clearExisting: true,
      filters: filters,
    );
  }

  // Refresh
  Future<void> refresh() async {
    await loadBNBs(page: 1, clearExisting: true);
  }

  // Legacy compatibility methods
  Future<void> loadFeaturedBnbs() async {
    _isFeaturedLoading = true;
    _featuredError = null;
    notifyListeners();

    try {
      final response = await _bnbService.getFeaturedBnbs();
      if (response.success && response.data != null) {
        _featuredBnbs = response.data!;
        _featuredError = null;
      } else {
        _featuredError = response.message ?? 'Failed to load featured BNBs';
        _featuredBnbs = [];
      }
    } catch (e) {
      _featuredError = ErrorHandler.getErrorMessage(e);
      _featuredBnbs = [];
    } finally {
      _isFeaturedLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMyBnbs() async {
    await _bnbService.getMyBnbs();
  }

  Future<void> loadManagedBnbs() async {
    await _bnbService.getManagedBnbs();
  }

  void clearSearch() {
    loadBNBs(clearExisting: true);
  }

  void setSelectedBnb(Bnb bnb) {
    // TODO: Implement BNB selection
  }

  // Private methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }
}
