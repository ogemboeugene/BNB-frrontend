import 'dart:io';
import '../../../../core/utils/http_service.dart';
import '../../../../core/utils/api_response.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/bnb.dart';

/// Service for handling BNB-related API calls
class BnbService {
  final HttpService _httpService;

  BnbService({HttpService? httpService}) : _httpService = httpService ?? HttpService();

  /// Get all BNBs with optional filters and pagination
  Future<PaginatedApiResponse<Bnb>> getBnbs({
    BnbFilters? filters,
    int page = 1,
    int perPage = 20,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    try {
      final Map<String, dynamic> queryParams = {
        'page': page,
        'per_page': perPage,
        'sort_by': sortBy,
        'sort_order': sortOrder,
      };

      // Add filters if provided
      if (filters != null) {
        queryParams.addAll(filters.toQueryParams());
      }

      final response = await _httpService.get(
        ApiEndpoints.bnbs,
        queryParameters: queryParams,
      );

      // Parse the paginated response
      final paginatedResponse = PaginatedApiResponse<Bnb>.fromJson(
        response.data,
        (json) => Bnb.fromJson(json as Map<String, dynamic>),
      );

      return paginatedResponse;
    } catch (e) {
      throw _handleException(e, 'Failed to fetch BNBs');
    }
  }

  /// Get featured BNBs
  Future<ApiResponse<List<Bnb>>> getFeaturedBnbs({int limit = 10}) async {
    try {
      final response = await _httpService.get(
        '${ApiEndpoints.bnbs}/featured',
        queryParameters: {'limit': limit},
      );

      final List<dynamic> data = response.data['data'] ?? [];
      final bnbs = data.map((json) => Bnb.fromJson(json)).toList();

      return ApiResponse<List<Bnb>>(
        data: bnbs,
        message: response.data['message'] ?? 'Featured BNBs fetched successfully',
      );
    } catch (e) {
      throw _handleException(e, 'Failed to fetch featured BNBs');
    }
  }

  /// Get a single BNB by ID
  Future<ApiResponse<Bnb>> getBnbById(int id) async {
    try {
      final response = await _httpService.get('${ApiEndpoints.bnbs}/$id');
      
      final bnb = Bnb.fromJson(response.data['data']);
      
      return ApiResponse<Bnb>(
        data: bnb,
        message: response.data['message'] ?? 'BNB fetched successfully',
      );
    } catch (e) {
      throw _handleException(e, 'Failed to fetch BNB details');
    }
  }

  /// Create a new BNB
  Future<ApiResponse<Bnb>> createBnb(BnbRequest request) async {
    try {
      final response = await _httpService.post(
        ApiEndpoints.bnbs,
        data: request.toJson(),
      );
      
      final bnb = Bnb.fromJson(response.data['data']);
      
      return ApiResponse<Bnb>(
        data: bnb,
        message: response.data['message'] ?? 'BNB created successfully',
      );
    } catch (e) {
      throw _handleException(e, 'Failed to create BNB');
    }
  }

  /// Update an existing BNB
  Future<ApiResponse<Bnb>> updateBnb(int id, BnbRequest request) async {
    try {
      final response = await _httpService.put(
        '${ApiEndpoints.bnbs}/$id',
        data: request.toJson(),
      );
      
      final bnb = Bnb.fromJson(response.data['data']);
      
      return ApiResponse<Bnb>(
        data: bnb,
        message: response.data['message'] ?? 'BNB updated successfully',
      );
    } catch (e) {
      throw _handleException(e, 'Failed to update BNB');
    }
  }

  /// Delete a BNB
  Future<ApiResponse<void>> deleteBnb(int id) async {
    try {
      final response = await _httpService.delete('${ApiEndpoints.bnbs}/$id');
      
      return ApiResponse<void>(
        data: null,
        message: response.data['message'] ?? 'BNB deleted successfully',
      );
    } catch (e) {
      throw _handleException(e, 'Failed to delete BNB');
    }
  }

  /// Upload BNB images
  Future<ApiResponse<List<BnbImage>>> uploadBnbImages(
    int bnbId,
    List<File> imageFiles, {
    List<String>? captions,
    int? primaryImageIndex,
  }) async {
    try {
      final formData = <String, dynamic>{};
      
      // Add image files
      for (int i = 0; i < imageFiles.length; i++) {
        final file = imageFiles[i];
        formData['images[$i]'] = await _httpService.dio.MultipartFile.fromFile(
          file.path,
          filename: file.path.split('/').last,
        );
      }

      // Add captions if provided
      if (captions != null) {
        for (int i = 0; i < captions.length && i < imageFiles.length; i++) {
          formData['captions[$i]'] = captions[i];
        }
      }

      // Set primary image
      if (primaryImageIndex != null && primaryImageIndex < imageFiles.length) {
        formData['primary_image_index'] = primaryImageIndex;
      }

      final response = await _httpService.post(
        '${ApiEndpoints.bnbs}/$bnbId/images',
        data: _httpService.dio.FormData.fromMap(formData),
      );

      final List<dynamic> data = response.data['data'] ?? [];
      final images = data.map((json) => BnbImage.fromJson(json)).toList();

      return ApiResponse<List<BnbImage>>(
        data: images,
        message: response.data['message'] ?? 'Images uploaded successfully',
      );
    } catch (e) {
      throw _handleException(e, 'Failed to upload images');
    }
  }

  /// Delete a BNB image
  Future<ApiResponse<void>> deleteBnbImage(int bnbId, int imageId) async {
    try {
      final response = await _httpService.delete(
        '${ApiEndpoints.bnbs}/$bnbId/images/$imageId',
      );
      
      return ApiResponse<void>(
        data: null,
        message: response.data['message'] ?? 'Image deleted successfully',
      );
    } catch (e) {
      throw _handleException(e, 'Failed to delete image');
    }
  }

  /// Set primary image for a BNB
  Future<ApiResponse<void>> setPrimaryImage(int bnbId, int imageId) async {
    try {
      final response = await _httpService.patch(
        '${ApiEndpoints.bnbs}/$bnbId/images/$imageId/primary',
      );
      
      return ApiResponse<void>(
        data: null,
        message: response.data['message'] ?? 'Primary image set successfully',
      );
    } catch (e) {
      throw _handleException(e, 'Failed to set primary image');
    }
  }

  /// Get BNBs owned by the current user
  Future<PaginatedApiResponse<Bnb>> getMyBnbs({
    int page = 1,
    int perPage = 20,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    try {
      final response = await _httpService.get(
        '${ApiEndpoints.bnbs}/my-bnbs',
        queryParameters: {
          'page': page,
          'per_page': perPage,
          'sort_by': sortBy,
          'sort_order': sortOrder,
        },
      );

      final paginatedResponse = PaginatedApiResponse<Bnb>.fromJson(
        response.data,
        (json) => Bnb.fromJson(json as Map<String, dynamic>),
      );

      return paginatedResponse;
    } catch (e) {
      throw _handleException(e, 'Failed to fetch your BNBs');
    }
  }

  /// Get BNBs managed by the current caretaker
  Future<PaginatedApiResponse<Bnb>> getManagedBnbs({
    int page = 1,
    int perPage = 20,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    try {
      final response = await _httpService.get(
        '${ApiEndpoints.bnbs}/managed-bnbs',
        queryParameters: {
          'page': page,
          'per_page': perPage,
          'sort_by': sortBy,
          'sort_order': sortOrder,
        },
      );

      final paginatedResponse = PaginatedApiResponse<Bnb>.fromJson(
        response.data,
        (json) => Bnb.fromJson(json as Map<String, dynamic>),
      );

      return paginatedResponse;
    } catch (e) {
      throw _handleException(e, 'Failed to fetch managed BNBs');
    }
  }

  /// Search BNBs by location or name
  Future<ApiResponse<List<Bnb>>> searchBnbs(
    String query, {
    int limit = 20,
  }) async {
    try {
      final response = await _httpService.get(
        '${ApiEndpoints.bnbs}/search',
        queryParameters: {
          'q': query,
          'limit': limit,
        },
      );

      final List<dynamic> data = response.data['data'] ?? [];
      final bnbs = data.map((json) => Bnb.fromJson(json)).toList();

      return ApiResponse<List<Bnb>>(
        data: bnbs,
        message: response.data['message'] ?? 'Search completed successfully',
      );
    } catch (e) {
      throw _handleException(e, 'Failed to search BNBs');
    }
  }

  /// Toggle BNB active status
  Future<ApiResponse<Bnb>> toggleBnbStatus(int id) async {
    try {
      final response = await _httpService.patch(
        '${ApiEndpoints.bnbs}/$id/toggle-status',
      );
      
      final bnb = Bnb.fromJson(response.data['data']);
      
      return ApiResponse<Bnb>(
        data: bnb,
        message: response.data['message'] ?? 'BNB status updated successfully',
      );
    } catch (e) {
      throw _handleException(e, 'Failed to update BNB status');
    }
  }

  /// Get BNB availability for date range
  Future<ApiResponse<Map<String, dynamic>>> getBnbAvailability(
    int id,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final response = await _httpService.get(
        '${ApiEndpoints.bnbs}/$id/availability',
        queryParameters: {
          'start_date': startDate.toIso8601String(),
          'end_date': endDate.toIso8601String(),
        },
      );

      return ApiResponse<Map<String, dynamic>>(
        data: response.data['data'],
        message: response.data['message'] ?? 'Availability fetched successfully',
      );
    } catch (e) {
      throw _handleException(e, 'Failed to fetch BNB availability');
    }
  }

  /// Get nearby BNBs
  Future<ApiResponse<List<Bnb>>> getNearbyBnbs(
    double latitude,
    double longitude, {
    double radiusKm = 10.0,
    int limit = 20,
  }) async {
    try {
      final response = await _httpService.get(
        '${ApiEndpoints.bnbs}/nearby',
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
          'radius_km': radiusKm,
          'limit': limit,
        },
      );

      final List<dynamic> data = response.data['data'] ?? [];
      final bnbs = data.map((json) => Bnb.fromJson(json)).toList();

      return ApiResponse<List<Bnb>>(
        data: bnbs,
        message: response.data['message'] ?? 'Nearby BNBs fetched successfully',
      );
    } catch (e) {
      throw _handleException(e, 'Failed to fetch nearby BNBs');
    }
  }

  /// Helper method to handle and convert exceptions
  Exception _handleException(dynamic error, String fallbackMessage) {
    if (error is ApiException) {
      return error;
    } else if (error is NetworkException) {
      return error;
    } else {
      return ApiException(
        message: fallbackMessage,
        statusCode: 500,
      );
    }
  }
}