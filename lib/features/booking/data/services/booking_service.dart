import 'dart:convert';
import '../../../../core/exceptions/api_exception.dart';
import '../../../../core/utils/api_client.dart';
import '../../../../features/auth/data/services/auth_service.dart';
import '../models/booking.dart';

/// Service for managing booking operations
class BookingService {
  final ApiClient _apiClient;
  final AuthService _authService;

  BookingService({
    ApiClient? apiClient,
    AuthService? authService,
  })  : _apiClient = apiClient ?? ApiClient.instance,
        _authService = authService ?? AuthService.instance;

  /// Get all bookings with optional filters
  Future<List<Booking>> getBookings({
    int page = 1,
    int limit = 20,
    BookingFilter? filter,
  }) async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw ApiException(message: 'Authentication required', statusCode: 401);
      }

      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (filter != null) {
        queryParams.addAll(filter.toQueryParameters());
      }

      final response = await _apiClient.get(
        '/bookings',
        queryParameters: queryParams,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final bookingsJson = data['data'] as List<dynamic>;
        return bookingsJson
            .map((json) => Booking.fromJson(json))
            .toList();
      } else {
        throw ApiException(
          message: 'Failed to load bookings',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Get a specific booking by ID
  Future<Booking> getBooking(int bookingId) async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw ApiException(message: 'Authentication required', statusCode: 401);
      }

      final response = await _apiClient.get(
        '/bookings/$bookingId',
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Booking.fromJson(data['data']);
      } else if (response.statusCode == 404) {
        throw ApiException(message: 'Booking not found', statusCode: 404);
      } else {
        throw ApiException(
          message: 'Failed to load booking',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Create a new booking
  Future<BookingConfirmation> createBooking(BookingRequest request) async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw ApiException(message: 'Authentication required', statusCode: 401);
      }

      final response = await _apiClient.post(
        '/bookings',
        body: json.encode(request.toJson()),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return BookingConfirmation.fromJson(data['data']);
      } else if (response.statusCode == 400) {
        final data = json.decode(response.body);
        throw ApiException(message: data['message'] ?? 'Invalid booking data', statusCode: 400);
      } else if (response.statusCode == 409) {
        throw ApiException(message: 'Property not available for selected dates', statusCode: 409);
      } else {
        throw ApiException(
          message: 'Failed to create booking',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Confirm a pending booking
  Future<Booking> confirmBooking(int bookingId) async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw ApiException(message: 'Authentication required', statusCode: 401);
      }

      final response = await _apiClient.put(
        '/bookings/$bookingId/confirm',
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Booking.fromJson(data['data']);
      } else if (response.statusCode == 404) {
        throw ApiException(message: 'Booking not found', statusCode: 404);
      } else if (response.statusCode == 400) {
        final data = json.decode(response.body);
        throw ApiException(message: data['message'] ?? 'Cannot confirm booking', statusCode: 400);
      } else {
        throw ApiException(
          message: 'Failed to confirm booking',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Cancel a booking
  Future<Booking> cancelBooking(
    int bookingId,
    BookingCancellationRequest request,
  ) async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw ApiException(message: 'Authentication required', statusCode: 401);
      }

      final response = await _apiClient.put(
        '/bookings/$bookingId/cancel',
        body: json.encode(request.toJson()),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Booking.fromJson(data['data']);
      } else if (response.statusCode == 404) {
        throw ApiException(message: 'Booking not found', statusCode: 404);
      } else if (response.statusCode == 400) {
        final data = json.decode(response.body);
        throw ApiException(message: data['message'] ?? 'Cannot cancel booking', statusCode: 400);
      } else {
        throw ApiException(
          message: 'Failed to cancel booking',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Modify a booking
  Future<Booking> modifyBooking(
    int bookingId,
    BookingModificationRequest request,
  ) async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw ApiException(message: 'Authentication required', statusCode: 401);
      }

      final response = await _apiClient.put(
        '/bookings/$bookingId/modify',
        body: json.encode(request.toJson()),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Booking.fromJson(data['data']);
      } else if (response.statusCode == 404) {
        throw ApiException(message: 'Booking not found', statusCode: 404);
      } else if (response.statusCode == 400) {
        final data = json.decode(response.body);
        throw ApiException(message: data['message'] ?? 'Cannot modify booking', statusCode: 400);
      } else if (response.statusCode == 409) {
        throw ApiException(message: 'Property not available for new dates', statusCode: 409);
      } else {
        throw ApiException(
          message: 'Failed to modify booking',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Get booking history for current user
  Future<List<Booking>> getBookingHistory({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw ApiException(message: 'Authentication required', statusCode: 401);
      }

      final response = await _apiClient.get(
        '/bookings/history',
        queryParameters: {
          'page': page.toString(),
          'limit': limit.toString(),
        },
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final bookingsJson = data['data'] as List<dynamic>;
        return bookingsJson
            .map((json) => Booking.fromJson(json))
            .toList();
      } else {
        throw ApiException(
          message: 'Failed to load booking history',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Get upcoming bookings for current user
  Future<List<Booking>> getUpcomingBookings() async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw ApiException(message: 'Authentication required', statusCode: 401);
      }

      final response = await _apiClient.get(
        '/bookings/upcoming',
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final bookingsJson = data['data'] as List<dynamic>;
        return bookingsJson
            .map((json) => Booking.fromJson(json))
            .toList();
      } else {
        throw ApiException(
          message: 'Failed to load upcoming bookings',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Calculate booking cost
  Future<Map<String, dynamic>> calculateBookingCost({
    required int bnbId,
    required String checkIn,
    required String checkOut,
    required int guests,
  }) async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw ApiException(message: 'Authentication required', statusCode: 401);
      }

      final response = await _apiClient.post(
        '/bookings/calculate-cost',
        body: json.encode({
          'bnb_id': bnbId,
          'check_in': checkIn,
          'check_out': checkOut,
          'guests': guests,
        }),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data'];
      } else if (response.statusCode == 400) {
        final data = json.decode(response.body);
        throw ApiException(message: data['message'] ?? 'Invalid calculation data', statusCode: 400);
      } else {
        throw ApiException(
          message: 'Failed to calculate booking cost',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Get booking receipt/invoice
  Future<String> getBookingReceipt(int bookingId) async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw ApiException(message: 'Authentication required', statusCode: 401);
      }

      final response = await _apiClient.get(
        '/bookings/$bookingId/receipt',
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/pdf',
        },
      );

      if (response.statusCode == 200) {
        return response.body;
      } else if (response.statusCode == 404) {
        throw ApiException(message: 'Booking not found', statusCode: 404);
      } else {
        throw ApiException(
          message: 'Failed to get booking receipt',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Submit booking payment
  Future<Map<String, dynamic>> submitPayment({
    required int bookingId,
    required String paymentMethod,
    required Map<String, dynamic> paymentData,
  }) async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw ApiException(message: 'Authentication required', statusCode: 401);
      }

      final response = await _apiClient.post(
        '/bookings/$bookingId/payment',
        body: json.encode({
          'payment_method': paymentMethod,
          'payment_data': paymentData,
        }),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data'];
      } else if (response.statusCode == 400) {
        final data = json.decode(response.body);
        throw ApiException(message: data['message'] ?? 'Payment failed', statusCode: 400);
      } else if (response.statusCode == 404) {
        throw ApiException(message: 'Booking not found', statusCode: 404);
      } else {
        throw ApiException(
          message: 'Failed to process payment',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }
}
