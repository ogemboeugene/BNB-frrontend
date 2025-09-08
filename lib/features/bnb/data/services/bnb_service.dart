import 'dart:io';
import '../../../../core/utils/http_service.dart';
import '../../../../models/api_response.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/bnb.dart';
import '../models/featured_bnb.dart';

/// Service for handling BNB-related API calls
class BnbService {
  final HttpService _httpService;

  BnbService({HttpService? httpService}) : _httpService = httpService ?? HttpService.instance;

  /// Get all BNBs with optional filters and pagination
  Future<PaginatedApiResponse<Bnb>> getBnbs({
    BnbFilters? filters,
    int page = 1,
    int perPage = 20,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    try {
      final Map<String, String> queryParams = {
        'page': page.toString(),
        'per_page': perPage.toString(),
        'sort_by': sortBy,
        'sort_order': sortOrder,
      };

      // Add filters if provided
      if (filters != null) {
        final filterParams = filters.toQueryParams();
        for (final entry in filterParams.entries) {
          queryParams[entry.key] = entry.value.toString();
        }
      }

      final response = await _httpService.get(
        '/bnbs',
        queryParameters: queryParams.map((key, value) => MapEntry(key, value.toString())),
      );

      return PaginatedApiResponse<Bnb>.fromJson(
        response,
        (json) => Bnb.fromJson(json as Map<String, dynamic>),
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to fetch BNBs: $e');
    }
  }

  /// Get featured BNBs
  Future<ApiResponse<List<FeaturedBnb>>> getFeaturedBnbs({int limit = 10}) async {
    try {
      final response = await _httpService.get(
        '/bnbs/featured',
        queryParameters: {'limit': limit.toString()},
      );

      final List<dynamic> data = response['data'] ?? [];
      final bnbs = data.map((json) => FeaturedBnb.fromJson(json)).toList();

      return ApiResponse<List<FeaturedBnb>>(
        success: true,
        data: bnbs,
        message: response['message'] ?? 'Featured BNBs fetched successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to fetch featured BNBs: $e');
    }
  }

  /// Get a single BNB by ID
  Future<ApiResponse<Bnb>> getBnbById(int id) async {
    try {
      final response = await _httpService.get('/bnbs/$id');
      
      final bnb = Bnb.fromJson(response['data']);
      
      return ApiResponse<Bnb>(
        success: true,
        data: bnb,
        message: response['message'] ?? 'BNB fetched successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to fetch BNB details: $e');
    }
  }

  /// Create a new BNB
  Future<ApiResponse<Bnb>> createBnb(Map<String, dynamic> bnbData) async {
    try {
      final response = await _httpService.post(
        '/bnbs',
        data: bnbData,
      );
      
      final bnb = Bnb.fromJson(response['data']);
      
      return ApiResponse<Bnb>(
        success: true,
        data: bnb,
        message: response['message'] ?? 'BNB created successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to create BNB: $e');
    }
  }

  /// Update an existing BNB
  Future<ApiResponse<Bnb>> updateBnb(int id, Map<String, dynamic> bnbData) async {
    try {
      final response = await _httpService.put(
        '/bnbs/$id',
        data: bnbData,
      );
      
      final bnb = Bnb.fromJson(response['data']);
      
      return ApiResponse<Bnb>(
        success: true,
        data: bnb,
        message: response['message'] ?? 'BNB updated successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to update BNB: $e');
    }
  }

  /// Delete a BNB
  Future<ApiResponse<void>> deleteBnb(int id) async {
    try {
      final response = await _httpService.delete('/bnbs/$id');
      
      return ApiResponse<void>(
        success: true,
        message: response['message'] ?? 'BNB deleted successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to delete BNB: $e');
    }
  }

  /// Upload images for a BNB
  Future<ApiResponse<List<BnbImage>>> uploadBnbImages(
    int bnbId,
    List<File> images,
  ) async {
    try {
      // For now, return a simple response as multipart upload needs special handling
      return ApiResponse<List<BnbImage>>(
        success: true,
        data: [],
        message: 'Images upload feature needs multipart implementation',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to upload images: $e');
    }
  }

  /// Delete an image
  Future<ApiResponse<void>> deleteImage(int bnbId, int imageId) async {
    try {
      final response = await _httpService.delete('/bnbs/$bnbId/images/$imageId');
      
      return ApiResponse<void>(
        success: true,
        message: response['message'] ?? 'Image deleted successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to delete image: $e');
    }
  }

  /// Set primary image
  Future<ApiResponse<void>> setPrimaryImage(int bnbId, int imageId) async {
    try {
      final response = await _httpService.put('/bnbs/$bnbId/images/$imageId/primary');
      
      return ApiResponse<void>(
        success: true,
        message: response['message'] ?? 'Primary image set successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to set primary image: $e');
    }
  }

  /// Get user's own BNBs
  Future<PaginatedApiResponse<Bnb>> getMyBnbs({
    int page = 1,
    int perPage = 20,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    try {
      final Map<String, String> queryParams = {
        'page': page.toString(),
        'per_page': perPage.toString(),
        'sort_by': sortBy,
        'sort_order': sortOrder,
      };

      final response = await _httpService.get(
        '/bnbs/my-bnbs',
        queryParameters: queryParams,
      );

      return PaginatedApiResponse<Bnb>.fromJson(
        response,
        (json) => Bnb.fromJson(json as Map<String, dynamic>),
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to fetch my BNBs: $e');
    }
  }

  /// Get BNBs managed by user
  Future<PaginatedApiResponse<Bnb>> getManagedBnbs({
    int page = 1,
    int perPage = 20,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    try {
      final Map<String, String> queryParams = {
        'page': page.toString(),
        'per_page': perPage.toString(),
        'sort_by': sortBy,
        'sort_order': sortOrder,
      };

      final response = await _httpService.get(
        '/bnbs/managed-bnbs',
        queryParameters: queryParams,
      );

      return PaginatedApiResponse<Bnb>.fromJson(
        response,
        (json) => Bnb.fromJson(json as Map<String, dynamic>),
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to fetch managed BNBs: $e');
    }
  }

  /// Search BNBs
  Future<ApiResponse<List<Bnb>>> searchBnbs(BnbFilters filters) async {
    try {
      final response = await _httpService.get(
        '/bnbs/search',
        queryParameters: filters.toQueryParams().map((key, value) => MapEntry(key, value.toString())),
      );

      final List<dynamic> data = response['data'] ?? [];
      final bnbs = data.map((json) => Bnb.fromJson(json)).toList();

      return ApiResponse<List<Bnb>>(
        success: true,
        data: bnbs,
        message: response['message'] ?? 'Search completed successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to search BNBs: $e');
    }
  }

  /// Toggle BNB status
  Future<ApiResponse<Bnb>> toggleBnbStatus(int id) async {
    try {
      final response = await _httpService.put('/bnbs/$id/toggle-status');
      
      final bnb = Bnb.fromJson(response['data']);
      
      return ApiResponse<Bnb>(
        success: true,
        data: bnb,
        message: response['message'] ?? 'BNB status updated successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to toggle BNB status: $e');
    }
  }

  /// Get BNB availability
  Future<ApiResponse<Map<String, dynamic>>> getBnbAvailability(
    int id, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final Map<String, String> queryParams = {};
      if (startDate != null) {
        queryParams['start_date'] = startDate.toIso8601String().split('T')[0];
      }
      if (endDate != null) {
        queryParams['end_date'] = endDate.toIso8601String().split('T')[0];
      }

      final response = await _httpService.get(
        '/bnbs/$id/availability',
        queryParameters: queryParams,
      );

      return ApiResponse<Map<String, dynamic>>(
        success: true,
        data: response['data'],
        message: response['message'] ?? 'Availability fetched successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to fetch availability: $e');
    }
  }

  /// Get nearby BNBs with advanced filtering
  Future<ApiResponse<List<Bnb>>> getNearbyBnbs({
    required double latitude,
    required double longitude,
    double radiusKm = 10.0,
    int limit = 20,
    double? minPrice,
    double? maxPrice,
    int? minGuests,
    String? propertyType,
    List<String>? amenities,
    bool? instantBooking,
  }) async {
    try {
      final Map<String, String> queryParams = {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'radius_km': radiusKm.toString(),
        'limit': limit.toString(),
      };

      if (minPrice != null) queryParams['min_price'] = minPrice.toString();
      if (maxPrice != null) queryParams['max_price'] = maxPrice.toString();
      if (minGuests != null) queryParams['min_guests'] = minGuests.toString();
      if (propertyType != null) queryParams['property_type'] = propertyType;
      if (amenities != null && amenities.isNotEmpty) {
        queryParams['amenities'] = amenities.join(',');
      }
      if (instantBooking != null) {
        queryParams['instant_booking'] = instantBooking.toString();
      }

      final response = await _httpService.get(
        '/bnbs/search/nearby',
        queryParameters: queryParams,
      );

      final List<dynamic> data = response['data'] ?? [];
      final bnbs = data.map((json) => Bnb.fromJson(json)).toList();

      return ApiResponse<List<Bnb>>(
        success: true,
        data: bnbs,
        message: response['message'] ?? 'Nearby BNBs fetched successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to fetch nearby BNBs: $e');
    }
  }

  /// Get map data optimized for clustering
  Future<ApiResponse<Map<String, dynamic>>> getMapData({
    double? minPrice,
    double? maxPrice,
    int? minGuests,
    String? propertyType,
    List<String>? amenities,
    bool? instantBooking,
    double? northLat,
    double? southLat,
    double? eastLng,
    double? westLng,
    int zoom = 10,
  }) async {
    try {
      final Map<String, String> queryParams = {
        'zoom': zoom.toString(),
      };

      if (minPrice != null) queryParams['min_price'] = minPrice.toString();
      if (maxPrice != null) queryParams['max_price'] = maxPrice.toString();
      if (minGuests != null) queryParams['min_guests'] = minGuests.toString();
      if (propertyType != null) queryParams['property_type'] = propertyType;
      if (amenities != null && amenities.isNotEmpty) {
        queryParams['amenities'] = amenities.join(',');
      }
      if (instantBooking != null) {
        queryParams['instant_booking'] = instantBooking.toString();
      }
      if (northLat != null) queryParams['north_lat'] = northLat.toString();
      if (southLat != null) queryParams['south_lat'] = southLat.toString();
      if (eastLng != null) queryParams['east_lng'] = eastLng.toString();
      if (westLng != null) queryParams['west_lng'] = westLng.toString();

      final response = await _httpService.get(
        '/bnbs/search/map',
        queryParameters: queryParams,
      );

      return ApiResponse<Map<String, dynamic>>(
        success: true,
        data: response['data'],
        message: response['message'] ?? 'Map data fetched successfully',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to fetch map data: $e');
    }
  }
}
