import 'dart:io';
import '../../../../core/utils/base_provider.dart';
import '../../data/models/complaint_models.dart';
import '../../data/services/complaint_service.dart';

/// Provider for managing complaint state
class ComplaintProvider extends BaseProvider {
  final ComplaintService _complaintService;

  ComplaintProvider(this._complaintService);

  List<Complaint> _complaints = [];
  List<Complaint> get complaints => _complaints;

  ComplaintStats? _stats;
  ComplaintStats? get stats => _stats;

  ComplaintStatus? _statusFilter;
  ComplaintStatus? get statusFilter => _statusFilter;

  ComplaintCategory? _categoryFilter;
  ComplaintCategory? get categoryFilter => _categoryFilter;

  ComplaintPriority? _priorityFilter;
  ComplaintPriority? get priorityFilter => _priorityFilter;

  int _currentPage = 1;
  bool _hasMorePages = true;
  bool get hasMorePages => _hasMorePages;

  bool _isLoading = false;
  @override
  bool get isLoading => _isLoading;

  /// Load complaints with optional filters
  Future<void> loadComplaints({
    bool refresh = false,
    ComplaintStatus? status,
    ComplaintCategory? category,
    ComplaintPriority? priority,
  }) async {
    if (refresh) {
      _currentPage = 1;
      _hasMorePages = true;
      _complaints.clear();
    }

    if (!_hasMorePages && !refresh) return;

    setLoading(refresh ? true : false);
    setError('');

    try {
      final response = await _complaintService.getComplaints(
        status: status ?? _statusFilter,
        category: category ?? _categoryFilter,
        priority: priority ?? _priorityFilter,
        page: _currentPage,
      );

      if (response.success && response.data != null) {
        if (refresh) {
          _complaints = response.data!;
        } else {
          _complaints.addAll(response.data!);
        }

        _currentPage++;
        _hasMorePages = response.data!.isNotEmpty;
        
        // Update filters
        _statusFilter = status ?? _statusFilter;
        _categoryFilter = category ?? _categoryFilter;
        _priorityFilter = priority ?? _priorityFilter;
      } else {
        setError(response.message ?? 'Failed to load complaints');
      }
    } catch (e) {
      setError('Failed to load complaints: $e');
    } finally {
      setLoading(false);
    }
  }

  /// Load complaint statistics
  Future<void> loadStats() async {
    try {
      final response = await _complaintService.getComplaintStats();
      
      if (response.success && response.data != null) {
        _stats = response.data;
        notifyListeners();
      }
    } catch (e) {
      // Silent error for stats - not critical
    }
  }

  /// Submit a new complaint
  Future<bool> submitComplaint({
    required String title,
    required String description,
    required ComplaintCategory category,
    required ComplaintPriority priority,
    int? bnbId,
    List<File>? attachments,
  }) async {
    setLoading(true);
    setError('');

    try {
      final response = await _complaintService.createComplaint(
        title: title,
        description: description,
        category: category,
        priority: priority,
        bnbId: bnbId?.toString(),
        attachments: attachments?.map((file) => file.path).toList(),
      );

      if (response.success && response.data != null) {
        // Add the new complaint to the beginning of the list
        _complaints.insert(0, response.data!);
        
        // Refresh stats
        loadStats();
        
        return true;
      } else {
        setError(response.message ?? 'Failed to submit complaint');
        return false;
      }
    } catch (e) {
      setError('Failed to submit complaint: $e');
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// Update complaint status
  Future<bool> updateComplaintStatus(
    int complaintId,
    ComplaintStatus status,
    {String? resolution}
  ) async {
    setLoading(true);
    clearError();

    try {
      final response = await _complaintService.updateComplaintStatus(
        complaintId,
        status,
        resolution: resolution ?? '',
      );

      if (response.success && response.data != null) {
        // Update the complaint in the list
        final complaintIndex = _complaints.indexWhere((c) => c.id == complaintId);
        if (complaintIndex != -1) {
          _complaints[complaintIndex] = response.data!;
        }
        
        // Refresh stats
        loadStats();
        
        return true;
      } else {
        setError(response.message ?? 'Failed to update complaint status');
        return false;
      }
    } catch (e) {
      setError('Failed to update complaint: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Filter complaints by status
  void filterByStatus(ComplaintStatus? status) {
    if (_statusFilter != status) {
      loadComplaints(refresh: true, status: status);
    }
  }

  /// Filter complaints by category
  void filterByCategory(ComplaintCategory? category) {
    if (_categoryFilter != category) {
      loadComplaints(refresh: true, category: category);
    }
  }

  /// Filter complaints by priority
  void filterByPriority(ComplaintPriority? priority) {
    if (_priorityFilter != priority) {
      loadComplaints(refresh: true, priority: priority);
    }
  }

  /// Clear all filters
  void clearFilters() {
    if (_statusFilter != null || _categoryFilter != null || _priorityFilter != null) {
      _statusFilter = null;
      _categoryFilter = null;
      _priorityFilter = null;
      loadComplaints(refresh: true);
    }
  }

  /// Get filtered complaints (client-side filtering for quick display)
  List<Complaint> getFilteredComplaints({
    ComplaintStatus? status,
    ComplaintCategory? category,
    ComplaintPriority? priority,
    String? searchQuery,
  }) {
    var filtered = List<Complaint>.from(_complaints);

    if (status != null) {
      filtered = filtered.where((c) => c.status == status).toList();
    }

    if (category != null) {
      filtered = filtered.where((c) => c.category == category).toList();
    }

    if (priority != null) {
      filtered = filtered.where((c) => c.priority == priority).toList();
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      filtered = filtered.where((c) {
        return c.title.toLowerCase().contains(query) ||
               c.description.toLowerCase().contains(query) ||
               c.formattedId.toLowerCase().contains(query);
      }).toList();
    }

    return filtered;
  }

  /// Get open complaints count
  int get openComplaintsCount {
    return _complaints.where((c) => c.status == ComplaintStatus.open).length;
  }

  /// Get urgent complaints count
  int get urgentComplaintsCount {
    return _complaints.where((c) => c.priority == ComplaintPriority.urgent).length;
  }

  /// Get resolved complaints count
  int get resolvedComplaintsCount {
    return _complaints.where((c) => c.isResolved).length;
  }

  /// Clear all data
  void clear() {
    _complaints.clear();
    _stats = null;
    _statusFilter = null;
    _categoryFilter = null;
    _priorityFilter = null;
    _currentPage = 1;
    _hasMorePages = true;
    setError('');
    setLoading(false);
  }
}
