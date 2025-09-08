import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import '../../../../config/api_config.dart';
import '../../../../services/token_service.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/api_response.dart';
import '../models/simple_bnb.dart';
import '../models/simple_bnb_request.dart';

/// Simple BNB service for handling API operations that match the backend structure
class SimpleBnbService {
  static SimpleBnbService? _instance;
  static SimpleBnbService get instance => _instance ??= SimpleBnbService._internal();

  final Logger _logger = Logger();

  SimpleBnbService._internal();

  /// Initialize the BNB service
  Future<void> init() async {
    _logger.d('SimpleBnbService initialized');
  }

  /// Get headers with optional authentication
  Future<Map<String, String>> _getHeaders({bool includeAuth = true}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (includeAuth) {
      final token = await TokenService.getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  /// Handle HTTP response and errors
  Map<String, dynamic> _handleResponse(http.Response response) {
    _logger.d('Response status: ${response.statusCode}');
    _logger.d('Response body: ${response.body}');

    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        return json.decode(response.body) as Map<String, dynamic>;
      } catch (e) {
        throw ApiException(message: 'Failed to parse response: $e');
      }
    } else {
      _handleHttpError(response);
      throw ApiException(
        message: 'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        statusCode: response.statusCode,
      );
    }
  }

  /// Handle different HTTP error status codes
  void _handleHttpError(http.Response response) {
    final Map<String, dynamic> errorData;
    
    try {
      errorData = json.decode(response.body) as Map<String, dynamic>;
    } catch (e) {
      throw ApiException(
        message: 'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        statusCode: response.statusCode,
      );
    }

    final String message = errorData['message'] as String? ?? 
                          'An error occurred';

    switch (response.statusCode) {
      case 401:
        throw UnauthorizedException(
          message: message,
          statusCode: response.statusCode,
        );
      case 403:
        throw ForbiddenException(
          message: message,
          statusCode: response.statusCode,
        );
      case 404:
        throw NotFoundException(
          message: message,
          statusCode: response.statusCode,
        );
      case 422:
        final errors = errorData['errors'] as Map<String, dynamic>?;
        final validationErrors = errors?.map((key, value) => MapEntry(
          key,
          value is List ? value.cast<String>() : [value.toString()],
        ));
        throw ValidationException(
          message: message,
          errors: validationErrors,
          statusCode: response.statusCode,
        );
      case 500:
      default:
        throw ServerException(
          message: message,
          statusCode: response.statusCode,
        );
    }
  }

  /// Get all BNBs with optional filtering and pagination
  Future<ApiResponse<PaginatedSimpleBnbResponse>> getBnbs({
    int page = 1,
    int perPage = 15,
    bool? availability,
    String? location,
    double? minPrice,
    double? maxPrice,
    String? name,
    String sortBy = 'created_at',
    String sortDirection = 'desc',
  }) async {
    try {
      _logger.d('Fetching BNBs - page: $page, perPage: $perPage');

      // Build query parameters
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
        'sort_by': sortBy,
        'sort_direction': sortDirection,
      };

      if (availability != null) queryParams['availability'] = availability.toString();
      if (location != null && location.isNotEmpty) queryParams['location'] = location;
      if (minPrice != null) queryParams['min_price'] = minPrice.toString();
      if (maxPrice != null) queryParams['max_price'] = maxPrice.toString();
      if (name != null && name.isNotEmpty) queryParams['name'] = name;

      final uri = Uri.parse('${ApiConfig.baseUrl}/bnbs').replace(
        queryParameters: queryParams,
      );

      final response = await http.get(
        uri,
        headers: await _getHeaders(includeAuth: false),
      ).timeout(ApiConfig.timeout);

      final data = _handleResponse(response);
      final paginatedResponse = PaginatedSimpleBnbResponse.fromJson(data);

      _logger.d('Successfully fetched ${paginatedResponse.data.length} BNBs');

      return ApiResponse.success(
        data: paginatedResponse,
        message: 'BNBs retrieved successfully',
      );
    } on SocketException {
      _logger.e('Network error while fetching BNBs');
      return ApiResponse.error(
        message: AppConstants.networkErrorMessage,
      );
    } on ApiException catch (e) {
      _logger.e('API error while fetching BNBs: ${e.message}');
      return ApiResponse.error(
        message: e.message,
        statusCode: e.statusCode,
      );
    } catch (e) {
      _logger.e('Unexpected error while fetching BNBs: $e');
      return ApiResponse.error(
        message: AppConstants.genericErrorMessage,
      );
    }
  }

  /// Get a specific BNB by ID
  Future<ApiResponse<SimpleBnb>> getBnbById(int id) async {
    try {
      _logger.d('Fetching BNB with ID: $id');

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/bnbs/$id'),
        headers: await _getHeaders(includeAuth: false),
      ).timeout(ApiConfig.timeout);

      final data = _handleResponse(response);
      final bnb = SimpleBnb.fromJson(data['data'] as Map<String, dynamic>);

      _logger.d('Successfully fetched BNB: ${bnb.name}');

      return ApiResponse.success(
        data: bnb,
        message: 'BNB retrieved successfully',
      );
    } on SocketException {
      _logger.e('Network error while fetching BNB $id');
      return ApiResponse.error(
        message: AppConstants.networkErrorMessage,
      );
    } on ApiException catch (e) {
      _logger.e('API error while fetching BNB $id: ${e.message}');
      return ApiResponse.error(
        message: e.message,
        statusCode: e.statusCode,
      );
    } catch (e) {
      _logger.e('Unexpected error while fetching BNB $id: $e');
      return ApiResponse.error(
        message: AppConstants.genericErrorMessage,
      );
    }
  }

  /// Create a new BNB
  Future<ApiResponse<SimpleBnb>> createBnb(SimpleBnbRequest request) async {
    try {
      _logger.d('Creating new BNB: ${request.name}');

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/bnbs'),
        headers: await _getHeaders(),
        body: json.encode(request.toJson()),
      ).timeout(ApiConfig.timeout);

      final data = _handleResponse(response);
      final bnb = SimpleBnb.fromJson(data['data'] as Map<String, dynamic>);

      _logger.d('Successfully created BNB: ${bnb.name}');

      return ApiResponse.success(
        data: bnb,
        message: 'BNB created successfully',
      );
    } on SocketException {
      _logger.e('Network error while creating BNB');
      return ApiResponse.error(
        message: AppConstants.networkErrorMessage,
      );
    } on ValidationException catch (e) {
      _logger.e('Validation error while creating BNB: ${e.message}');
      return ApiResponse.error(
        message: e.message,
        errors: e.errors?.values.expand((e) => e).toList(),
        statusCode: e.statusCode,
      );
    } on ApiException catch (e) {
      _logger.e('API error while creating BNB: ${e.message}');
      return ApiResponse.error(
        message: e.message,
        statusCode: e.statusCode,
      );
    } catch (e) {
      _logger.e('Unexpected error while creating BNB: $e');
      return ApiResponse.error(
        message: AppConstants.genericErrorMessage,
      );
    }
  }

  /// Update an existing BNB
  Future<ApiResponse<SimpleBnb>> updateBnb(int id, SimpleBnbRequest request) async {
    try {
      _logger.d('Updating BNB $id: ${request.name}');

      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/bnbs/$id'),
        headers: await _getHeaders(),
        body: json.encode(request.toJson()),
      ).timeout(ApiConfig.timeout);

      final data = _handleResponse(response);
      final bnb = SimpleBnb.fromJson(data['data'] as Map<String, dynamic>);

      _logger.d('Successfully updated BNB: ${bnb.name}');

      return ApiResponse.success(
        data: bnb,
        message: 'BNB updated successfully',
      );
    } on SocketException {
      _logger.e('Network error while updating BNB $id');
      return ApiResponse.error(
        message: AppConstants.networkErrorMessage,
      );
    } on ValidationException catch (e) {
      _logger.e('Validation error while updating BNB $id: ${e.message}');
      return ApiResponse.error(
        message: e.message,
        errors: e.errors?.values.expand((e) => e).toList(),
        statusCode: e.statusCode,
      );
    } on ApiException catch (e) {
      _logger.e('API error while updating BNB $id: ${e.message}');
      return ApiResponse.error(
        message: e.message,
        statusCode: e.statusCode,
      );
    } catch (e) {
      _logger.e('Unexpected error while updating BNB $id: $e');
      return ApiResponse.error(
        message: AppConstants.genericErrorMessage,
      );
    }
  }

  /// Delete a BNB by ID
  Future<ApiResponse<void>> deleteBnb(int id) async {
    try {
      _logger.d('Deleting BNB $id');

      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/bnbs/$id'),
        headers: await _getHeaders(),
      ).timeout(ApiConfig.timeout);

      final data = _handleResponse(response);

      _logger.d('Successfully deleted BNB $id');

      return ApiResponse.success(
        message: data['message'] as String? ?? 'BNB deleted successfully',
      );
    } on SocketException {
      _logger.e('Network error while deleting BNB $id');
      return ApiResponse.error(
        message: AppConstants.networkErrorMessage,
      );
    } on ApiException catch (e) {
      _logger.e('API error while deleting BNB $id: ${e.message}');
      return ApiResponse.error(
        message: e.message,
        statusCode: e.statusCode,
      );
    } catch (e) {
      _logger.e('Unexpected error while deleting BNB $id: $e');
      return ApiResponse.error(
        message: AppConstants.genericErrorMessage,
      );
    }
  }

  /// Get featured BNBs
  Future<ApiResponse<List<SimpleBnb>>> getFeaturedBnbs() async {
    try {
      _logger.d('Fetching featured BNBs');

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/bnbs/featured'),
        headers: await _getHeaders(includeAuth: false),
      ).timeout(ApiConfig.timeout);

      final data = _handleResponse(response);
      
      // Handle both single data object and array responses
      List<SimpleBnb> bnbs;
      if (data['data'] is List) {
        bnbs = (data['data'] as List<dynamic>)
            .map((item) => SimpleBnb.fromJson(item as Map<String, dynamic>))
            .toList();
      } else if (data['data'] != null) {
        // If it's a single object, wrap it in a list
        bnbs = [SimpleBnb.fromJson(data['data'] as Map<String, dynamic>)];
      } else {
        // If data is null or empty, return empty list
        bnbs = [];
      }

      _logger.d('Successfully fetched ${bnbs.length} featured BNBs');

      return ApiResponse.success(
        data: bnbs,
        message: 'Featured BNBs retrieved successfully',
      );
    } on SocketException {
      _logger.e('Network error while fetching featured BNBs');
      return ApiResponse.error(
        message: AppConstants.networkErrorMessage,
      );
    } on ApiException catch (e) {
      _logger.e('API error while fetching featured BNBs: ${e.message}');
      return ApiResponse.error(
        message: e.message,
        statusCode: e.statusCode,
      );
    } catch (e) {
      _logger.e('Unexpected error while fetching featured BNBs: $e');
      return ApiResponse.error(
        message: AppConstants.genericErrorMessage,
      );
    }
  }
}