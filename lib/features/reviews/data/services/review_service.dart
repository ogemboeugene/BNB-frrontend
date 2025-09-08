import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/constants/app_constants.dart';
import '../../../auth/data/services/auth_service.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/review.dart';

/// Service for managing reviews
class ReviewService {
  static const String _baseUrl = AppConstants.baseUrl;
  final AuthService _authService = AuthService.instance;

  /// Get headers for authenticated requests
  Future<Map<String, String>> get _authHeaders async {
    final token = _authService.authToken;
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// Get headers for public requests
  Map<String, String> get _publicHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  /// Get paginated reviews for a specific BNB property
  Future<ReviewListResponse> getPropertyReviews(
    int bnbId, {
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/bnbs/$bnbId/reviews')
          .replace(queryParameters: {
        'page': page.toString(),
        if (perPage != 15) 'per_page': perPage.toString(),
      });

      final response = await http.get(url, headers: _publicHeaders);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['success'] == true) {
          return ReviewListResponse.fromJson(responseData);
        } else {
          throw ApiException(
            message: responseData['message'] ?? 'Failed to fetch reviews',
            statusCode: response.statusCode,
          );
        }
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        throw ApiException(
            message: errorData['message'] ?? 'Failed to fetch reviews',
            statusCode: response.statusCode,
          );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Create a new review for a BNB property
  Future<Review> createReview(int bnbId, ReviewRequest request) async {
    try {
      final url = Uri.parse('$_baseUrl/bnbs/$bnbId/reviews');
      final headers = await _authHeaders;

      final response = await http.post(
        url,
        headers: headers,
        body: json.encode(request.toJson()),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 201) {
        if (responseData['success'] == true) {
          return Review.fromJson(responseData['data']);
        } else {
          throw ApiException(
            message: responseData['message'] ?? 'Failed to create review',
            statusCode: response.statusCode,
          );
        }
      } else {
        throw ApiException(
          message: responseData['message'] ?? 'Failed to create review',
          statusCode: response.statusCode,
          data: responseData['errors'],
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Update an existing review
  Future<Review> updateReview(int reviewId, ReviewUpdateRequest request) async {
    try {
      final url = Uri.parse('$_baseUrl/reviews/$reviewId');
      final headers = await _authHeaders;

      final response = await http.put(
        url,
        headers: headers,
        body: json.encode(request.toJson()),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        if (responseData['success'] == true) {
          return Review.fromJson(responseData['data']);
        } else {
          throw ApiException(
            message: responseData['message'] ?? 'Failed to update review',
            statusCode: response.statusCode,
          );
        }
      } else {
        throw ApiException(
          message: responseData['message'] ?? 'Failed to update review',
          statusCode: response.statusCode,
          data: responseData['errors'],
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Delete a review
  Future<void> deleteReview(int reviewId) async {
    try {
      final url = Uri.parse('$_baseUrl/reviews/$reviewId');
      final headers = await _authHeaders;

      final response = await http.delete(url, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['success'] != true) {
          throw ApiException(
            message: responseData['message'] ?? 'Failed to delete review',
            statusCode: response.statusCode,
          );
        }
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        throw ApiException(
            message: errorData['message'] ?? 'Failed to delete review',
            statusCode: response.statusCode,
          );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Get review statistics for a BNB property
  Future<ReviewStats> getReviewStats(int bnbId) async {
    try {
      final url = Uri.parse('$_baseUrl/bnbs/$bnbId/reviews/stats');

      final response = await http.get(url, headers: _publicHeaders);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['success'] == true) {
          return ReviewStats.fromJson(responseData['data']);
        } else {
          throw ApiException(
            message: responseData['message'] ?? 'Failed to fetch review statistics',
            statusCode: response.statusCode,
          );
        }
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        throw ApiException(
            message: errorData['message'] ?? 'Failed to fetch review statistics',
            statusCode: response.statusCode,
          );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Get user's own reviews
  Future<List<Review>> getUserReviews({
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/user/reviews')
          .replace(queryParameters: {
        'page': page.toString(),
        if (perPage != 15) 'per_page': perPage.toString(),
      });

      final headers = await _authHeaders;
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['success'] == true) {
          final List<dynamic> reviewsData = responseData['data'];
          return reviewsData.map((json) => Review.fromJson(json)).toList();
        } else {
          throw ApiException(
            message: responseData['message'] ?? 'Failed to fetch user reviews',
            statusCode: response.statusCode,
          );
        }
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        throw ApiException(
            message: errorData['message'] ?? 'Failed to fetch user reviews',
            statusCode: response.statusCode,
          );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Check if user can review a specific BNB
  Future<bool> canUserReview(int bnbId) async {
    try {
      final url = Uri.parse('$_baseUrl/bnbs/$bnbId/can-review');
      final headers = await _authHeaders;

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData['can_review'] ?? false;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  /// Report a review as inappropriate
  Future<void> reportReview(int reviewId, String reason) async {
    try {
      final url = Uri.parse('$_baseUrl/reviews/$reviewId/report');
      final headers = await _authHeaders;

      final response = await http.post(
        url,
        headers: headers,
        body: json.encode({'reason': reason}),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['success'] != true) {
          throw ApiException(
            message: responseData['message'] ?? 'Failed to report review',
            statusCode: response.statusCode,
          );
        }
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        throw ApiException(
            message: errorData['message'] ?? 'Failed to report review',
            statusCode: response.statusCode,
          );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }
}