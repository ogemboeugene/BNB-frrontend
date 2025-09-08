import 'package:flutter/foundation.dart';
import '../../../core/errors/exceptions.dart';
import '../data/models/calendar.dart';
import '../data/services/calendar_service.dart';

/// Provider for managing calendar and availability state
class CalendarProvider extends ChangeNotifier {
  final CalendarService _calendarService;

  CalendarProvider({required CalendarService calendarService})
      : _calendarService = calendarService;

  // Calendar Data State
  final Map<int, CalendarData> _calendarData = {};
  final Map<int, bool> _loadingCalendars = {};
  final Map<int, String> _calendarErrors = {};

  // Availability Check State
  final Map<String, AvailabilityCheckResponse> _availabilityChecks = {};
  final Set<String> _loadingChecks = {};
  final Map<String, String> _checkErrors = {};

  // UI State
  CalendarViewMode _viewMode = CalendarViewMode.month;
  DateTime _selectedDate = DateTime.now();
  CalendarFilter _filter = const CalendarFilter();
  final Set<DateTime> _selectedDates = {};

  // Getters
  Map<int, CalendarData> get calendarData => Map.unmodifiable(_calendarData);
  CalendarViewMode get viewMode => _viewMode;
  DateTime get selectedDate => _selectedDate;
  CalendarFilter get filter => _filter;
  Set<DateTime> get selectedDates => Set.unmodifiable(_selectedDates);

  bool isCalendarLoading(int bnbId) => _loadingCalendars[bnbId] ?? false;
  String? getCalendarError(int bnbId) => _calendarErrors[bnbId];
  CalendarData? getCalendarData(int bnbId) => _calendarData[bnbId];

  bool isAvailabilityCheckLoading(String key) => _loadingChecks.contains(key);
  String? getAvailabilityCheckError(String key) => _checkErrors[key];
  AvailabilityCheckResponse? getAvailabilityCheck(String key) => _availabilityChecks[key];

  /// Load calendar data for a specific BNB
  Future<void> loadCalendar(
    int bnbId, {
    DateTime? startDate,
    DateTime? endDate,
    bool refresh = false,
  }) async {
    final start = startDate ?? DateTime.now();
    final end = endDate ?? DateTime.now().add(const Duration(days: 90));

    if (_loadingCalendars[bnbId] == true && !refresh) return;

    _loadingCalendars[bnbId] = true;
    _calendarErrors.remove(bnbId);
    notifyListeners();

    try {
      final response = await _calendarService.getAvailabilityCalendar(
        bnbId,
        startDate: start,
        endDate: end,
      );

      if (response.success && response.data != null) {
        _calendarData[bnbId] = response.data!;
        _calendarErrors.remove(bnbId);
      } else {
        _calendarErrors[bnbId] = response.message ?? 'Failed to load calendar';
      }
    } catch (e) {
      if (e is ApiException) {
        _calendarErrors[bnbId] = e.message;
      } else {
        _calendarErrors[bnbId] = 'An unexpected error occurred while loading calendar';
      }
      debugPrint('Error loading calendar for BNB $bnbId: $e');
    } finally {
      _loadingCalendars[bnbId] = false;
      notifyListeners();
    }
  }

  /// Check availability for specific dates
  Future<void> checkAvailability(
    int bnbId, {
    required DateTime checkIn,
    required DateTime checkOut,
    bool refresh = false,
  }) async {
    final key = _generateAvailabilityKey(bnbId, checkIn, checkOut);

    if (_loadingChecks.contains(key) && !refresh) return;

    if (!_calendarService.isValidDateRange(checkIn, checkOut)) {
      _checkErrors[key] = 'Invalid date range';
      notifyListeners();
      return;
    }

    _loadingChecks.add(key);
    _checkErrors.remove(key);
    notifyListeners();

    try {
      final response = await _calendarService.checkAvailability(
        bnbId,
        checkIn: checkIn,
        checkOut: checkOut,
      );

      if (response.success && response.data != null) {
        _availabilityChecks[key] = response.data!;
        _checkErrors.remove(key);
      } else {
        _checkErrors[key] = response.message ?? 'Failed to check availability';
      }
    } catch (e) {
      if (e is ApiException) {
        _checkErrors[key] = e.message;
      } else {
        _checkErrors[key] = 'An unexpected error occurred while checking availability';
      }
      debugPrint('Error checking availability for BNB $bnbId: $e');
    } finally {
      _loadingChecks.remove(key);
      notifyListeners();
    }
  }

  /// Update availability for specific dates
  Future<bool> updateAvailability(
    int bnbId, {
    required List<CalendarUpdateDate> dates,
  }) async {
    try {
      final response = await _calendarService.updateAvailability(
        bnbId,
        dates: dates,
      );

      if (response.success && response.data != null) {
        // Update local calendar data with the new values
        final existingData = _calendarData[bnbId];
        if (existingData != null) {
          final updatedCalendar = existingData.calendar.map((day) {
            final updateDate = response.data!.firstWhere(
              (updated) => updated.date == day.date,
              orElse: () => day,
            );
            return updateDate;
          }).toList();

          _calendarData[bnbId] = CalendarData(
            bnb: existingData.bnb,
            calendar: updatedCalendar,
          );
          notifyListeners();
        }
        return true;
      } else {
        debugPrint('Failed to update availability: ${response.message}');
        return false;
      }
    } catch (e) {
      debugPrint('Error updating availability: $e');
      return false;
    }
  }

  /// Block dates for a specific date range
  Future<bool> blockDates(
    int bnbId, {
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    try {
      final response = await _calendarService.blockDates(
        bnbId,
        startDate: startDate,
        endDate: endDate,
        reason: reason,
      );

      if (response.success) {
        // Refresh calendar data to reflect the blocked dates
        await loadCalendar(bnbId, refresh: true);
        return true;
      } else {
        debugPrint('Failed to block dates: ${response.message}');
        return false;
      }
    } catch (e) {
      debugPrint('Error blocking dates: $e');
      return false;
    }
  }

  /// Unblock dates
  Future<bool> unblockDates(
    int bnbId, {
    required List<DateTime> dates,
    double? defaultPrice,
  }) async {
    try {
      final response = await _calendarService.unblockDates(
        bnbId,
        dates: dates,
        defaultPrice: defaultPrice,
      );

      if (response.success) {
        // Update local calendar data
        final existingData = _calendarData[bnbId];
        if (existingData != null && response.data != null) {
          final updatedCalendar = existingData.calendar.map((day) {
            final updateDate = response.data!.firstWhere(
              (updated) => updated.date == day.date,
              orElse: () => day,
            );
            return updateDate;
          }).toList();

          _calendarData[bnbId] = CalendarData(
            bnb: existingData.bnb,
            calendar: updatedCalendar,
          );
          notifyListeners();
        }
        return true;
      } else {
        debugPrint('Failed to unblock dates: ${response.message}');
        return false;
      }
    } catch (e) {
      debugPrint('Error unblocking dates: $e');
      return false;
    }
  }

  /// Set view mode
  void setViewMode(CalendarViewMode mode) {
    if (_viewMode != mode) {
      _viewMode = mode;
      notifyListeners();
    }
  }

  /// Set selected date
  void setSelectedDate(DateTime date) {
    if (_selectedDate != date) {
      _selectedDate = date;
      notifyListeners();
    }
  }

  /// Update filter
  void updateFilter(CalendarFilter newFilter) {
    if (_filter != newFilter) {
      _filter = newFilter;
      notifyListeners();
    }
  }

  /// Toggle date selection
  void toggleDateSelection(DateTime date) {
    final dateOnly = DateTime(date.year, date.month, date.day);
    if (_selectedDates.contains(dateOnly)) {
      _selectedDates.remove(dateOnly);
    } else {
      _selectedDates.add(dateOnly);
    }
    notifyListeners();
  }

  /// Clear date selection
  void clearDateSelection() {
    if (_selectedDates.isNotEmpty) {
      _selectedDates.clear();
      notifyListeners();
    }
  }

  /// Check if date is selected
  bool isDateSelected(DateTime date) {
    final dateOnly = DateTime(date.year, date.month, date.day);
    return _selectedDates.contains(dateOnly);
  }

  /// Get calendar days for current filter
  List<CalendarDay> getFilteredCalendarDays(int bnbId) {
    final calendarData = _calendarData[bnbId];
    if (calendarData == null) return [];

    List<CalendarDay> days = calendarData.calendar;

    // Apply filters
    if (_filter.showAvailableOnly == true) {
      days = days.where((day) => day.isAvailable).toList();
    }

    if (_filter.showBlockedOnly == true) {
      days = days.where((day) => !day.isAvailable).toList();
    }

    if (_filter.showWithPriceOverrides == true) {
      days = days.where((day) => day.priceOverride != null).toList();
    }

    if (_filter.startDate != null) {
      days = days.where((day) => 
        day.dateTime.isAfter(_filter.startDate!) || 
        day.dateTime.isAtSameMomentAs(_filter.startDate!)
      ).toList();
    }

    if (_filter.endDate != null) {
      days = days.where((day) => 
        day.dateTime.isBefore(_filter.endDate!) || 
        day.dateTime.isAtSameMomentAs(_filter.endDate!)
      ).toList();
    }

    return days;
  }

  /// Clear all data for a specific BNB
  void clearBnbData(int bnbId) {
    _calendarData.remove(bnbId);
    _loadingCalendars.remove(bnbId);
    _calendarErrors.remove(bnbId);
    
    // Clear availability checks for this BNB
    final keysToRemove = _availabilityChecks.keys
        .where((key) => key.startsWith('${bnbId}_'))
        .toList();
    
    for (final key in keysToRemove) {
      _availabilityChecks.remove(key);
      _checkErrors.remove(key);
      _loadingChecks.remove(key);
    }
    
    notifyListeners();
  }

  /// Clear all data
  void clearAllData() {
    _calendarData.clear();
    _loadingCalendars.clear();
    _calendarErrors.clear();
    _availabilityChecks.clear();
    _loadingChecks.clear();
    _checkErrors.clear();
    _selectedDates.clear();
    notifyListeners();
  }

  /// Get availability summary for a BNB
  Map<String, int> getAvailabilitySummary(int bnbId) {
    final calendarData = _calendarData[bnbId];
    if (calendarData == null) {
      return {
        'total': 0,
        'available': 0,
        'blocked': 0,
        'withPriceOverrides': 0,
      };
    }

    final total = calendarData.calendar.length;
    final available = calendarData.calendar.where((day) => day.isAvailable).length;
    final blocked = total - available;
    final withPriceOverrides = calendarData.calendar
        .where((day) => day.priceOverride != null)
        .length;

    return {
      'total': total,
      'available': available,
      'blocked': blocked,
      'withPriceOverrides': withPriceOverrides,
    };
  }

  /// Generate availability check key
  String _generateAvailabilityKey(int bnbId, DateTime checkIn, DateTime checkOut) {
    final checkInStr = '${checkIn.year}-${checkIn.month.toString().padLeft(2, '0')}-${checkIn.day.toString().padLeft(2, '0')}';
    final checkOutStr = '${checkOut.year}-${checkOut.month.toString().padLeft(2, '0')}-${checkOut.day.toString().padLeft(2, '0')}';
    return '${bnbId}_${checkInStr}_$checkOutStr';
  }

}