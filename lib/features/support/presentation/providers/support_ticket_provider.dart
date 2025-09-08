import 'package:flutter/foundation.dart';
import '../../data/models/support_ticket.dart';
import '../../data/services/support_ticket_service.dart';
import '../../../../core/errors/exceptions.dart';

/// Provider for managing support ticket state and operations
class SupportTicketProvider extends ChangeNotifier {
  final SupportTicketService _ticketService = SupportTicketService();

  // Tickets state
  List<SupportTicket> _tickets = [];
  TicketMeta? _ticketMeta;
  SupportTicket? _selectedTicket;
  Map<String, dynamic>? _ticketStats;

  // Loading states
  bool _isLoading = false;
  bool _isCreatingTicket = false;
  bool _isUpdatingTicket = false;
  bool _isLoadingTicket = false;
  bool _isLoadingStats = false;

  // Error states
  String? _error;
  String? _createError;
  String? _updateError;

  // Pagination
  int _currentPage = 1;
  bool _hasMorePages = true;

  // Filters
  TicketStatus? _statusFilter;
  TicketPriority? _priorityFilter;
  TicketCategory? _categoryFilter;
  String? _searchQuery;

  // Getters
  List<SupportTicket> get tickets => List.unmodifiable(_tickets);
  TicketMeta? get ticketMeta => _ticketMeta;
  SupportTicket? get selectedTicket => _selectedTicket;
  Map<String, dynamic>? get ticketStats => _ticketStats;

  bool get isLoading => _isLoading;
  bool get isCreatingTicket => _isCreatingTicket;
  bool get isUpdatingTicket => _isUpdatingTicket;
  bool get isLoadingTicket => _isLoadingTicket;
  bool get isLoadingStats => _isLoadingStats;

  String? get error => _error;
  String? get createError => _createError;
  String? get updateError => _updateError;

  int get currentPage => _currentPage;
  bool get hasMorePages => _hasMorePages;

  TicketStatus? get statusFilter => _statusFilter;
  TicketPriority? get priorityFilter => _priorityFilter;
  TicketCategory? get categoryFilter => _categoryFilter;
  String? get searchQuery => _searchQuery;

  /// Clear all errors
  void clearErrors() {
    _error = null;
    _createError = null;
    _updateError = null;
    notifyListeners();
  }

  /// Clear all data and reset state
  void clearData() {
    _tickets.clear();
    _ticketMeta = null;
    _selectedTicket = null;
    _ticketStats = null;
    _currentPage = 1;
    _hasMorePages = true;
    _statusFilter = null;
    _priorityFilter = null;
    _categoryFilter = null;
    _searchQuery = null;
    clearErrors();
    notifyListeners();
  }

  /// Load user's support tickets
  Future<void> loadUserTickets({
    bool refresh = false,
    int perPage = 15,
  }) async {
    if (refresh) {
      _currentPage = 1;
      _hasMorePages = true;
      _tickets.clear();
    }

    if (!_hasMorePages && !refresh) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _ticketService.getUserTickets(
        page: _currentPage,
        perPage: perPage,
        status: _statusFilter,
        priority: _priorityFilter,
      );

      if (refresh) {
        _tickets = response.data;
      } else {
        _tickets.addAll(response.data);
      }

      _ticketMeta = response.meta;
      _currentPage = response.meta.currentPage + 1;
      _hasMorePages = response.meta.currentPage < response.meta.lastPage;

    } catch (e) {
      _error = e is ApiException ? e.message : 'Failed to load support tickets';
      if (kDebugMode) {
        print('Error loading support tickets: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create a new support ticket
  Future<bool> createTicket(SupportTicketRequest request) async {
    _isCreatingTicket = true;
    _createError = null;
    notifyListeners();

    try {
      final ticket = await _ticketService.createTicket(request);
      
      // Add the new ticket to the beginning of the list
      _tickets.insert(0, ticket);
      
      // Update total count if meta exists
      if (_ticketMeta != null) {
        _ticketMeta = _ticketMeta!.copyWith(
          total: _ticketMeta!.total + 1,
        );
      }

      return true;
    } catch (e) {
      _createError = e is ApiException ? e.message : 'Failed to create support ticket';
      if (kDebugMode) {
        print('Error creating support ticket: $e');
      }
      return false;
    } finally {
      _isCreatingTicket = false;
      notifyListeners();
    }
  }

  /// Load a specific support ticket
  Future<void> loadTicket(int ticketId) async {
    _isLoadingTicket = true;
    notifyListeners();

    try {
      _selectedTicket = await _ticketService.getTicket(ticketId);
    } catch (e) {
      _error = e is ApiException ? e.message : 'Failed to load support ticket';
      if (kDebugMode) {
        print('Error loading support ticket: $e');
      }
    } finally {
      _isLoadingTicket = false;
      notifyListeners();
    }
  }

  /// Update an existing support ticket
  Future<bool> updateTicket(int ticketId, SupportTicketUpdateRequest request) async {
    _isUpdatingTicket = true;
    _updateError = null;
    notifyListeners();

    try {
      final updatedTicket = await _ticketService.updateTicket(ticketId, request);
      
      // Update the ticket in the list
      final index = _tickets.indexWhere((t) => t.id == ticketId);
      if (index != -1) {
        _tickets[index] = updatedTicket;
      }

      // Update selected ticket if it's the same
      if (_selectedTicket?.id == ticketId) {
        _selectedTicket = updatedTicket;
      }

      return true;
    } catch (e) {
      _updateError = e is ApiException ? e.message : 'Failed to update support ticket';
      if (kDebugMode) {
        print('Error updating support ticket: $e');
      }
      return false;
    } finally {
      _isUpdatingTicket = false;
      notifyListeners();
    }
  }

  /// Close a support ticket
  Future<bool> closeTicket(int ticketId, {String? message}) async {
    return updateTicket(
      ticketId,
      SupportTicketUpdateRequest(
        status: TicketStatus.closed,
        message: message,
      ),
    );
  }

  /// Reopen a support ticket
  Future<bool> reopenTicket(int ticketId, {String? message}) async {
    return updateTicket(
      ticketId,
      SupportTicketUpdateRequest(
        status: TicketStatus.open,
        message: message,
      ),
    );
  }

  /// Load ticket statistics
  Future<void> loadTicketStats() async {
    _isLoadingStats = true;
    notifyListeners();

    try {
      _ticketStats = await _ticketService.getTicketStats();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading ticket stats: $e');
      }
    } finally {
      _isLoadingStats = false;
      notifyListeners();
    }
  }

  /// Search tickets
  Future<void> searchTickets(String query) async {
    _searchQuery = query;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await _ticketService.searchTickets(
        query,
        status: _statusFilter,
        priority: _priorityFilter,
        category: _categoryFilter,
      );
      
      _tickets = results;
      _hasMorePages = false; // Search results don't support pagination
      _ticketMeta = null;

    } catch (e) {
      _error = e is ApiException ? e.message : 'Failed to search tickets';
      if (kDebugMode) {
        print('Error searching tickets: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear search and reload tickets
  Future<void> clearSearch() async {
    _searchQuery = null;
    await loadUserTickets(refresh: true);
  }

  /// Set status filter
  void setStatusFilter(TicketStatus? status) {
    if (_statusFilter != status) {
      _statusFilter = status;
      loadUserTickets(refresh: true);
    }
  }

  /// Set priority filter
  void setPriorityFilter(TicketPriority? priority) {
    if (_priorityFilter != priority) {
      _priorityFilter = priority;
      loadUserTickets(refresh: true);
    }
  }

  /// Set category filter
  void setCategoryFilter(TicketCategory? category) {
    if (_categoryFilter != category) {
      _categoryFilter = category;
      loadUserTickets(refresh: true);
    }
  }

  /// Clear all filters
  void clearFilters() {
    _statusFilter = null;
    _priorityFilter = null;
    _categoryFilter = null;
    loadUserTickets(refresh: true);
  }

  /// Get tickets by status
  List<SupportTicket> getTicketsByStatus(TicketStatus status) {
    return _tickets.where((ticket) => ticket.status == status).toList();
  }

  /// Get active tickets (open or in progress)
  List<SupportTicket> get activeTickets {
    return _tickets.where((ticket) => ticket.isActive).toList();
  }

  /// Get resolved tickets
  List<SupportTicket> get resolvedTickets {
    return _tickets.where((ticket) => ticket.isResolved).toList();
  }

  /// Get tickets by priority
  List<SupportTicket> getTicketsByPriority(TicketPriority priority) {
    return _tickets.where((ticket) => ticket.priority == priority).toList();
  }

  /// Get high priority tickets
  List<SupportTicket> get highPriorityTickets {
    return _tickets.where((ticket) => 
        ticket.priority == TicketPriority.high || 
        ticket.priority == TicketPriority.urgent).toList();
  }

  /// Get available categories
  List<TicketCategory> get availableCategories {
    return _ticketService.getTicketCategories();
  }

  /// Get available priorities
  List<TicketPriority> get availablePriorities {
    return _ticketService.getTicketPriorities();
  }

  /// Get available statuses
  List<TicketStatus> get availableStatuses {
    return _ticketService.getTicketStatuses();
  }

  /// Upload attachment
  Future<String?> uploadAttachment(String filePath) async {
    try {
      return await _ticketService.uploadAttachment(filePath);
    } catch (e) {
      if (kDebugMode) {
        print('Error uploading attachment: $e');
      }
      return null;
    }
  }
}

/// Extension for copying TicketMeta with new values
extension TicketMetaCopyWith on TicketMeta {
  TicketMeta copyWith({
    int? currentPage,
    int? lastPage,
    int? perPage,
    int? total,
  }) {
    return TicketMeta(
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      perPage: perPage ?? this.perPage,
      total: total ?? this.total,
    );
  }
}