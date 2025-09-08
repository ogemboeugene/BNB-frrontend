import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/api_response.dart';
import '../../../../core/utils/storage_service.dart';
import '../../../auth/data/services/auth_service.dart';
import '../models/analytics.dart';

/// Service for handling analytics-related API operations
class AnalyticsService {
  static AnalyticsService? _instance;
  static AnalyticsService get instance => _instance ??= AnalyticsService._internal();

  final StorageService _storageService = StorageService.instance;
  final AuthService _authService = AuthService.instance;

  AnalyticsService._internal();

  /// Get user dashboard analytics
  Future<ApiResponse<DashboardAnalytics>> getDashboardAnalytics({
    AnalyticsPeriod? period,
  }) async {
    try {
      final token = await _storageService.getAuthToken();
      if (token == null) {
        throw const ApiException(message: 'Authentication token not found');
      }

      final uri = Uri.parse('${AppConstants.baseUrl}/dashboard/analytics');
      
      // Add period query parameter if provided
      final queryParams = <String, String>{};
      if (period != null) {
        queryParams['period'] = period.apiValue;
      }
      
      final finalUri = queryParams.isNotEmpty 
          ? uri.replace(queryParameters: queryParams)
          : uri;

      final response = await http.get(
        finalUri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));

      final decodedResponse = json.decode(response.body);

      if (response.statusCode == 200) {
        final analytics = DashboardAnalytics.fromJson(decodedResponse['data']);
        return ApiResponse.success(
          data: analytics,
          message: decodedResponse['message'] ?? 'Analytics retrieved successfully',
        );
      } else if (response.statusCode == 401) {
        await _authService.logout();
        throw const ApiException(message: 'Authentication failed');
      } else {
        throw ApiException(message: 
          decodedResponse['message'] ?? 'Failed to fetch analytics',
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Get analytics for a specific property
  Future<ApiResponse<PropertyAnalytics>> getPropertyAnalytics(
    int propertyId, {
    AnalyticsPeriod? period,
  }) async {
    try {
      final token = await _storageService.getAuthToken();
      if (token == null) {
        throw const ApiException(message: 'Authentication token not found');
      }

      final uri = Uri.parse('${AppConstants.baseUrl}/bnbs/$propertyId/analytics');
      
      // Add period query parameter if provided
      final queryParams = <String, String>{};
      if (period != null) {
        queryParams['period'] = period.apiValue;
      }
      
      final finalUri = queryParams.isNotEmpty 
          ? uri.replace(queryParameters: queryParams)
          : uri;

      final response = await http.get(
        finalUri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));

      final decodedResponse = json.decode(response.body);

      if (response.statusCode == 200) {
        final analytics = PropertyAnalytics.fromJson(decodedResponse['data']);
        return ApiResponse.success(
          data: analytics,
          message: decodedResponse['message'] ?? 'Property analytics retrieved successfully',
        );
      } else if (response.statusCode == 401) {
        await _authService.logout();
        throw const ApiException(message: 'Authentication failed');
      } else if (response.statusCode == 404) {
        throw const ApiException(message: 'Property not found');
      } else {
        throw ApiException(message: 
          decodedResponse['message'] ?? 'Failed to fetch property analytics',
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Get analytics for multiple properties
  Future<ApiResponse<List<PropertyAnalytics>>> getBulkPropertyAnalytics(
    List<int> propertyIds, {
    AnalyticsPeriod? period,
  }) async {
    try {
      final token = await _storageService.getAuthToken();
      if (token == null) {
        throw const ApiException(message: 'Authentication token not found');
      }

      final uri = Uri.parse('${AppConstants.baseUrl}/bnbs/analytics/bulk');
      
      final requestBody = <String, dynamic>{
        'property_ids': propertyIds,
        if (period != null) 'period': period.apiValue,
      };

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
        body: json.encode(requestBody),
      ).timeout(const Duration(seconds: 30));

      final decodedResponse = json.decode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic> analyticsData = decodedResponse['data'];
        final analytics = analyticsData
            .map((item) => PropertyAnalytics.fromJson(item))
            .toList();
        
        return ApiResponse.success(
          data: analytics,
          message: decodedResponse['message'] ?? 'Bulk analytics retrieved successfully',
        );
      } else if (response.statusCode == 401) {
        await _authService.logout();
        throw const ApiException(message: 'Authentication failed');
      } else {
        throw ApiException(message: 
          decodedResponse['message'] ?? 'Failed to fetch bulk analytics',
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Export analytics data
  Future<ApiResponse<String>> exportAnalytics({
    List<int>? propertyIds,
    AnalyticsPeriod? period,
    String format = 'csv',
  }) async {
    try {
      final token = await _storageService.getAuthToken();
      if (token == null) {
        throw const ApiException(message: 'Authentication token not found');
      }

      final uri = Uri.parse('${AppConstants.baseUrl}/analytics/export');
      
      final requestBody = <String, dynamic>{
        'format': format,
        if (propertyIds != null) 'property_ids': propertyIds,
        if (period != null) 'period': period.apiValue,
      };

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
        body: json.encode(requestBody),
      ).timeout(const Duration(seconds: 60));

      final decodedResponse = json.decode(response.body);

      if (response.statusCode == 200) {
        final downloadUrl = decodedResponse['data']['download_url'];
        return ApiResponse.success(
          data: downloadUrl,
          message: decodedResponse['message'] ?? 'Export ready for download',
        );
      } else if (response.statusCode == 401) {
        await _authService.logout();
        throw const ApiException(message: 'Authentication failed');
      } else {
        throw ApiException(message: 
          decodedResponse['message'] ?? 'Failed to export analytics',
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }
}
