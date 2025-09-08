import '../../../../core/utils/http_service.dart';
import '../../../../core/utils/api_response.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../features/auth/data/services/auth_service.dart';
import '../models/calendar.dart';

/// Service for managing calendar operations in the WillingHost BNB Management System
class CalendarService {
  static CalendarService? _instance;
  static CalendarService get instance => _instance ??= CalendarService._internal();

  final HttpService _httpService = HttpService.instance;
  final AuthService _authService = AuthService.instance;

  CalendarService._internal();

  /// Get calendar data for a specific BNB
  Future<ApiResponse<CalendarData>> getCalendarData({
    required int bnbId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw const UnauthorizedException(message: 'Authentication required');
      }

      final queryParams = {
        'bnb_id': bnbId.toString(),
        'start_date': _formatDate(startDate),
        'end_date': _formatDate(endDate),
      };

      final response = await _httpService.get(
        '${AppConstants.baseUrl}/calendar',
        queryParameters: queryParams,
      );

      final calendarData = CalendarData.fromJson(response['data']);
      return ApiResponse.success(
        data: calendarData,
        message: response['message'] ?? 'Calendar retrieved successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Get availability calendar for a specific BNB
  Future<ApiResponse<CalendarData>> getAvailabilityCalendar(
    int bnbId, {
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    return getCalendarData(
      bnbId: bnbId,
      startDate: startDate,
      endDate: endDate,
    );
  }

  /// Check availability for specific dates
  Future<ApiResponse<AvailabilityCheckResponse>> checkAvailability(
    int bnbId, {
    required DateTime checkIn,
    required DateTime checkOut,
  }) async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw const UnauthorizedException(message: 'Authentication required');
      }

      final payload = {
        'bnb_id': bnbId,
        'check_in': _formatDate(checkIn),
        'check_out': _formatDate(checkOut),
      };

      final response = await _httpService.post(
        '${AppConstants.baseUrl}/calendar/check-availability',
        data: payload,
      );

      final availabilityResponse = AvailabilityCheckResponse.fromJson(response['data']);
      return ApiResponse.success(
        data: availabilityResponse,
        message: response['message'] ?? 'Availability checked successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Update availability for specific dates
  Future<ApiResponse<List<CalendarDay>>> updateAvailability(
    int bnbId, {
    required List<CalendarUpdateDate> dates,
  }) async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw const UnauthorizedException(message: 'Authentication required');
      }

      final payload = {
        'bnb_id': bnbId,
        'dates': dates.map((date) => date.toJson()).toList(),
      };

      final response = await _httpService.post(
        '${AppConstants.baseUrl}/calendar/update-availability',
        data: payload,
      );

      final updatedDays = (response['data'] as List)
          .map((json) => CalendarDay.fromJson(json))
          .toList();
      
      return ApiResponse.success(
        data: updatedDays,
        message: response['message'] ?? 'Availability updated successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Block dates for a specific date range
  Future<ApiResponse<void>> blockDates(
    int bnbId, {
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw const UnauthorizedException(message: 'Authentication required');
      }

      final payload = {
        'bnb_id': bnbId,
        'start_date': _formatDate(startDate),
        'end_date': _formatDate(endDate),
        'reason': reason,
      };

      final response = await _httpService.post(
        '${AppConstants.baseUrl}/calendar/block-dates',
        data: payload,
      );

      return ApiResponse.success(
        data: null,
        message: response['message'] ?? 'Dates blocked successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Unblock dates
  Future<ApiResponse<List<CalendarDay>>> unblockDates(
    int bnbId, {
    required List<DateTime> dates,
    double? defaultPrice,
  }) async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw const UnauthorizedException(message: 'Authentication required');
      }

      final payload = {
        'bnb_id': bnbId,
        'dates': dates.map((date) => _formatDate(date)).toList(),
        if (defaultPrice != null) 'default_price': defaultPrice,
      };

      final response = await _httpService.post(
        '${AppConstants.baseUrl}/calendar/unblock-dates',
        data: payload,
      );

      final updatedDays = (response['data'] as List)
          .map((json) => CalendarDay.fromJson(json))
          .toList();
      
      return ApiResponse.success(
        data: updatedDays,
        message: response['message'] ?? 'Dates unblocked successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Format date to string for API requests
  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Validate date range
  bool isValidDateRange(DateTime startDate, DateTime endDate) {
    return endDate.isAfter(startDate) && 
           startDate.isAfter(DateTime.now().subtract(const Duration(days: 1)));
  }
}
