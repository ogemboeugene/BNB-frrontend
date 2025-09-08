import 'package:flutter/foundation.dart';
import '../data/models/booking.dart';
import '../data/services/booking_service.dart';

/// Provider for managing booking state and operations
class BookingProvider with ChangeNotifier {
  final BookingService _bookingService;

  BookingProvider({BookingService? bookingService})
      : _bookingService = bookingService ?? BookingService();

  // Loading states
  bool _isLoading = false;
  bool _isLoadingBookings = false;
  bool _isCreatingBooking = false;
  bool _isCalculatingCost = false;

  // Data
  List<Booking> _bookings = [];
  List<Booking> _upcomingBookings = [];
  List<Booking> _bookingHistory = [];
  Booking? _selectedBooking;
  BookingFilter _filter = const BookingFilter();
  Map<String, dynamic>? _costCalculation;

  // Pagination
  int _currentPage = 1;
  bool _hasMorePages = true;

  // Error handling
  String? _error;

  // Getters
  bool get isLoading => _isLoading;
  bool get isLoadingBookings => _isLoadingBookings;
  bool get isCreatingBooking => _isCreatingBooking;
  bool get isCalculatingCost => _isCalculatingCost;
  
  List<Booking> get bookings => List.unmodifiable(_bookings);
  List<Booking> get upcomingBookings => List.unmodifiable(_upcomingBookings);
  List<Booking> get bookingHistory => List.unmodifiable(_bookingHistory);
  Booking? get selectedBooking => _selectedBooking;
  BookingFilter get filter => _filter;
  Map<String, dynamic>? get costCalculation => _costCalculation;
  
  int get currentPage => _currentPage;
  bool get hasMorePages => _hasMorePages;
  String? get error => _error;

  bool get hasBookings => _bookings.isNotEmpty;
  bool get hasUpcomingBookings => _upcomingBookings.isNotEmpty;
  bool get hasBookingHistory => _bookingHistory.isNotEmpty;

  // Filtered bookings
  List<Booking> get filteredBookings {
    var filtered = _bookings.where((booking) {
      if (_filter.status != null && booking.status != _filter.status) {
        return false;
      }
      if (_filter.paymentStatus != null && 
          booking.paymentStatus != _filter.paymentStatus) {
        return false;
      }
      if (_filter.startDate != null && 
          booking.checkInDate.isBefore(_filter.startDate!)) {
        return false;
      }
      if (_filter.endDate != null && 
          booking.checkOutDate.isAfter(_filter.endDate!)) {
        return false;
      }
      if (_filter.bnbName != null && _filter.bnbName!.isNotEmpty &&
          booking.bnb?.name.toLowerCase().contains(_filter.bnbName!.toLowerCase()) != true) {
        return false;
      }
      if (_filter.guestName != null && _filter.guestName!.isNotEmpty) {
        final fullName = '${booking.guestInfo.firstName} ${booking.guestInfo.lastName}'.toLowerCase();
        if (!fullName.contains(_filter.guestName!.toLowerCase())) {
          return false;
        }
      }
      return true;
    }).toList();

    // Sort by creation date (newest first)
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return filtered;
  }

  // Statistics
  int get totalBookings => _bookings.length;
  int get confirmedBookings => _bookings.where((b) => b.status == BookingStatus.confirmed).length;
  int get pendingBookings => _bookings.where((b) => b.status == BookingStatus.pending).length;
  int get cancelledBookings => _bookings.where((b) => b.status == BookingStatus.cancelled).length;

  double get totalRevenue => _bookings
      .where((b) => b.paymentStatus == PaymentStatus.paid)
      .fold(0.0, (sum, booking) => sum + booking.totalAmount);

  /// Load bookings with optional filters and pagination
  Future<void> loadBookings({
    bool refresh = false,
    BookingFilter? filter,
  }) async {
    if (refresh) {
      _currentPage = 1;
      _hasMorePages = true;
      _bookings.clear();
    }

    if (!_hasMorePages && !refresh) return;

    _setLoadingBookings(true);
    _clearError();

    try {
      if (filter != null) {
        _filter = filter;
      }

      final bookings = await _bookingService.getBookings(
        page: _currentPage,
        limit: 20,
        filter: _filter,
      );

      if (refresh) {
        _bookings = bookings;
      } else {
        _bookings.addAll(bookings);
      }

      _hasMorePages = bookings.length == 20;
      if (_hasMorePages) _currentPage++;

      notifyListeners();
    } catch (e) {
      _setError('Failed to load bookings: ${e.toString()}');
    } finally {
      _setLoadingBookings(false);
    }
  }

  /// Load more bookings (pagination)
  Future<void> loadMoreBookings() async {
    if (!_hasMorePages || _isLoadingBookings) return;
    await loadBookings();
  }

  /// Load a specific booking
  Future<void> loadBooking(int bookingId) async {
    _setLoading(true);
    _clearError();

    try {
      final booking = await _bookingService.getBooking(bookingId);
      _selectedBooking = booking;

      // Update in list if exists
      final index = _bookings.indexWhere((b) => b.id == bookingId);
      if (index != -1) {
        _bookings[index] = booking;
      }

      notifyListeners();
    } catch (e) {
      _setError('Failed to load booking: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Create a new booking
  Future<BookingConfirmation?> createBooking(BookingRequest request) async {
    _setCreatingBooking(true);
    _clearError();

    try {
      final confirmation = await _bookingService.createBooking(request);
      
      // Add to bookings list
      _bookings.insert(0, confirmation.booking);
      
      notifyListeners();
      return confirmation;
    } catch (e) {
      _setError('Failed to create booking: ${e.toString()}');
      return null;
    } finally {
      _setCreatingBooking(false);
    }
  }

  /// Confirm a booking
  Future<bool> confirmBooking(int bookingId) async {
    _setLoading(true);
    _clearError();

    try {
      final booking = await _bookingService.confirmBooking(bookingId);
      
      // Update in lists
      _updateBookingInLists(booking);
      
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to confirm booking: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Cancel a booking
  Future<bool> cancelBooking(int bookingId, BookingCancellationRequest request) async {
    _setLoading(true);
    _clearError();

    try {
      final booking = await _bookingService.cancelBooking(bookingId, request);
      
      // Update in lists
      _updateBookingInLists(booking);
      
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to cancel booking: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Modify a booking
  Future<bool> modifyBooking(int bookingId, BookingModificationRequest request) async {
    _setLoading(true);
    _clearError();

    try {
      final booking = await _bookingService.modifyBooking(bookingId, request);
      
      // Update in lists
      _updateBookingInLists(booking);
      
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to modify booking: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Load upcoming bookings
  Future<void> loadUpcomingBookings() async {
    _setLoading(true);
    _clearError();

    try {
      final bookings = await _bookingService.getUpcomingBookings();
      _upcomingBookings = bookings;
      notifyListeners();
    } catch (e) {
      _setError('Failed to load upcoming bookings: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Load booking history
  Future<void> loadBookingHistory({int page = 1}) async {
    _setLoading(true);
    _clearError();

    try {
      final bookings = await _bookingService.getBookingHistory(page: page);
      if (page == 1) {
        _bookingHistory = bookings;
      } else {
        _bookingHistory.addAll(bookings);
      }
      notifyListeners();
    } catch (e) {
      _setError('Failed to load booking history: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Calculate booking cost
  Future<void> calculateBookingCost({
    required int bnbId,
    required String checkIn,
    required String checkOut,
    required int guests,
  }) async {
    _setCalculatingCost(true);
    _clearError();

    try {
      final cost = await _bookingService.calculateBookingCost(
        bnbId: bnbId,
        checkIn: checkIn,
        checkOut: checkOut,
        guests: guests,
      );
      _costCalculation = cost;
      notifyListeners();
    } catch (e) {
      _setError('Failed to calculate cost: ${e.toString()}');
      _costCalculation = null;
    } finally {
      _setCalculatingCost(false);
    }
  }

  /// Clear cost calculation
  void clearCostCalculation() {
    _costCalculation = null;
    notifyListeners();
  }

  /// Apply filter
  void applyFilter(BookingFilter filter) {
    _filter = filter;
    loadBookings(refresh: true, filter: filter);
  }

  /// Clear filter
  void clearFilter() {
    _filter = const BookingFilter();
    loadBookings(refresh: true);
  }

  /// Set selected booking
  void setSelectedBooking(Booking? booking) {
    _selectedBooking = booking;
    notifyListeners();
  }

  /// Clear selected booking
  void clearSelectedBooking() {
    _selectedBooking = null;
    notifyListeners();
  }

  /// Refresh all data
  Future<void> refresh() async {
    await Future.wait([
      loadBookings(refresh: true),
      loadUpcomingBookings(),
    ]);
  }

  // Helper methods
  void _updateBookingInLists(Booking booking) {
    // Update in main bookings list
    final mainIndex = _bookings.indexWhere((b) => b.id == booking.id);
    if (mainIndex != -1) {
      _bookings[mainIndex] = booking;
    }

    // Update in upcoming bookings
    final upcomingIndex = _upcomingBookings.indexWhere((b) => b.id == booking.id);
    if (upcomingIndex != -1) {
      _upcomingBookings[upcomingIndex] = booking;
    }

    // Update in history
    final historyIndex = _bookingHistory.indexWhere((b) => b.id == booking.id);
    if (historyIndex != -1) {
      _bookingHistory[historyIndex] = booking;
    }

    // Update selected booking
    if (_selectedBooking?.id == booking.id) {
      _selectedBooking = booking;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setLoadingBookings(bool loading) {
    _isLoadingBookings = loading;
    notifyListeners();
  }

  void _setCreatingBooking(bool creating) {
    _isCreatingBooking = creating;
    notifyListeners();
  }

  void _setCalculatingCost(bool calculating) {
    _isCalculatingCost = calculating;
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