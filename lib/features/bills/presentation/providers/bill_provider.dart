import '../../../../core/utils/base_provider.dart';
import '../../data/models/bill.dart';
import '../../data/models/bill_summary.dart';
import '../../data/services/bill_service.dart';

/// Provider for managing bill state
class BillProvider extends BaseProvider {
  final BillService _billService;

  BillProvider(this._billService);

  List<Bill> _bills = [];
  List<Bill> get bills => _bills;

  BillSummary? _summary;
  BillSummary? get summary => _summary;

  BillStatus? _statusFilter;
  BillStatus? get statusFilter => _statusFilter;

  BillType? _typeFilter;
  BillType? get typeFilter => _typeFilter;

  int _currentPage = 1;
  bool _hasMorePages = true;
  bool get hasMorePages => _hasMorePages;

  String? _error;
  String? get error => _error;

  /// Load bills with optional filters
  Future<void> loadBills({
    bool refresh = false,
    BillStatus? status,
    BillType? type,
  }) async {
    if (refresh) {
      _currentPage = 1;
      _hasMorePages = true;
      _bills.clear();
    }

    if (!_hasMorePages && !refresh) return;

  setLoading(refresh ? true : false);
  setError('');

    try {
      final response = await _billService.getBills(
        status: status ?? _statusFilter,
        type: type ?? _typeFilter,
        page: _currentPage,
      );

      if (response.success && response.data != null) {
        if (refresh) {
          _bills = response.data!;
        } else {
          _bills.addAll(response.data!);
        }

        _currentPage++;
        _hasMorePages = response.data!.isNotEmpty;
        
        // Update filters
        _statusFilter = status ?? _statusFilter;
        _typeFilter = type ?? _typeFilter;
      } else {
        setError(response.message);
      }
    } catch (e) {
      setError('Failed to load bills: $e');
    } finally {
      setLoading(false);
    }
  }

  /// Load bill summary
  Future<void> loadSummary() async {
    try {
      final response = await _billService.getBillSummary();
      if (response.success && response.data != null) {
        _summary = BillSummary.fromJson(response.data!);
        notifyListeners();
      }
    } catch (e) {
      // Silent error for summary - not critical
    }
  }

  /// Pay a bill
  Future<bool> payBill(int billId, {
    required String paymentMethod,
    String? transactionId,
  }) async {
    setLoading(true);
    setError('');

    try {
      final response = await _billService.markAsPaid(
        billId,
        paymentMethod: paymentMethod,
        transactionId: transactionId,
      );

      if (response.success && response.data != null) {
        // Update the bill in the list
        final billIndex = _bills.indexWhere((bill) => bill.id == billId);
        if (billIndex != -1) {
          _bills[billIndex] = response.data!;
        }
        // Refresh summary
        loadSummary();
        return true;
      } else {
        setError(response.message);
        return false;
      }
    } catch (e) {
      setError('Failed to pay bill: $e');
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// Filter bills by status
  void filterByStatus(BillStatus? status) {
    if (_statusFilter != status) {
      loadBills(refresh: true, status: status);
    }
  }

  /// Filter bills by type
  void filterByType(BillType? type) {
    if (_typeFilter != type) {
      loadBills(refresh: true, type: type);
    }
  }

  /// Clear all filters
  void clearFilters() {
    if (_statusFilter != null || _typeFilter != null) {
      _statusFilter = null;
      _typeFilter = null;
      loadBills(refresh: true);
    }
  }

  /// Get filtered bills (client-side filtering for quick display)
  List<Bill> getFilteredBills({
    BillStatus? status,
    BillType? type,
    String? searchQuery,
  }) {
    var filtered = List<Bill>.from(_bills);

    if (status != null) {
      filtered = filtered.where((bill) => bill.status == status).toList();
    }

    if (type != null) {
      filtered = filtered.where((bill) => bill.type == type).toList();
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      filtered = filtered.where((bill) {
        return bill.title.toLowerCase().contains(query) ||
               bill.description.toLowerCase().contains(query);
      }).toList();
    }

    return filtered;
  }

  /// Get pending bills count
  int get pendingBillsCount {
    return _bills.where((bill) => bill.status == BillStatus.pending).length;
  }

  /// Get overdue bills count
  int get overdueBillsCount {
    return _bills.where((bill) => bill.isOverdue).length;
  }

  /// Get total pending amount
  double get totalPendingAmount {
    return _bills
        .where((bill) => bill.status == BillStatus.pending)
        .fold(0.0, (sum, bill) => sum + bill.amount);
  }

  /// Clear all data
  void clear() {
    _bills.clear();
    _summary = null;
    _statusFilter = null;
    _typeFilter = null;
    _currentPage = 1;
    _hasMorePages = true;
  setError('');
  setLoading(false);
  }
}
