import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../config/api_config.dart';
import '../../../../core/exceptions/api_exception.dart';
import '../../../bnb/data/models/bnb.dart';
import '../models/search.dart';

class SearchService {
  final http.Client _client;
  final String _baseUrl = ApiConfig.baseUrl;

  SearchService({http.Client? client}) : _client = client ?? http.Client();

  /// Search properties with advanced criteria
  Future<List<Bnb>> searchProperties({
    required SearchCriteria criteria,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final params = criteria.toQueryParameters();
      params['page'] = page.toString();
      params['limit'] = limit.toString();
      
      final uri = Uri.parse('$_baseUrl/properties/search').replace(
        queryParameters: params,
      );

      final response = await _client.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> properties = data['data'] ?? [];
        
        return properties
            .map((json) => Bnb.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw ApiException(
          message: 'Failed to search properties',
          statusCode: response.statusCode,
          data: response.body,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Failed to search properties: $e');
    }
  }

  /// Get search suggestions based on query
  Future<List<SearchSuggestion>> getSearchSuggestions({
    required String query,
    int limit = 10,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/search/suggestions').replace(
        queryParameters: {
          'query': query,
          'limit': limit.toString(),
        },
      );

      final response = await _client.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> suggestions = data['data'] ?? [];
        
        return suggestions
            .map((json) => SearchSuggestion.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw ApiException(
          message: 'Failed to get search suggestions',
          statusCode: response.statusCode,
          data: response.body,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Failed to get search suggestions: $e');
    }
  }

  /// Get popular searches
  Future<List<SearchSuggestion>> getPopularSearches({int limit = 10}) async {
    try {
      final uri = Uri.parse('$_baseUrl/search/popular').replace(
        queryParameters: {
          'limit': limit.toString(),
        },
      );

      final response = await _client.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> searches = data['data'] ?? [];
        
        return searches
            .map((json) => SearchSuggestion.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw ApiException(
          message: 'Failed to get popular searches',
          statusCode: response.statusCode,
          data: response.body,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Failed to get popular searches: $e');
    }
  }

  /// Get search history for user
  Future<List<SearchHistoryItem>> getSearchHistory({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/search/history').replace(
        queryParameters: {
          'page': page.toString(),
          'limit': limit.toString(),
        },
      );

      final response = await _client.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> history = data['data'] ?? [];
        
        return history
            .map((json) => SearchHistoryItem.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw ApiException(
          message: 'Failed to get search history',
          statusCode: response.statusCode,
          data: response.body,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Failed to get search history: $e');
    }
  }

  /// Save search to history
  Future<SearchHistoryItem> saveSearchHistory({
    required String title,
    required SearchCriteria criteria,
    required int resultCount,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_baseUrl/search/history'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'title': title,
          'criteria': criteria.toJson(),
          'result_count': resultCount,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return SearchHistoryItem.fromJson(data['data'] ?? data);
      } else {
        throw ApiException(
          message: 'Failed to save search history',
          statusCode: response.statusCode,
          data: response.body,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Failed to save search history: $e');
    }
  }

  /// Delete search history item
  Future<void> deleteSearchHistory(int historyId) async {
    try {
      final response = await _client.delete(
        Uri.parse('$_baseUrl/search/history/$historyId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ApiException(
          message: 'Failed to delete search history',
          statusCode: response.statusCode,
          data: response.body,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Failed to delete search history: $e');
    }
  }

  /// Clear all search history
  Future<void> clearSearchHistory() async {
    try {
      final response = await _client.delete(
        Uri.parse('$_baseUrl/search/history'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ApiException(
          message: 'Failed to clear search history',
          statusCode: response.statusCode,
          data: response.body,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Failed to clear search history: $e');
    }
  }

  /// Get available amenities for filtering
  Future<List<AmenityType>> getAvailableAmenities() async {
    try {
      final response = await _client.get(
        Uri.parse('$_baseUrl/properties/amenities'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> amenities = data['data'] ?? [];
        
        return amenities
            .map((amenity) {
              final amenityStr = amenity.toString();
              return AmenityType.values.firstWhere(
                (type) => type.value == amenityStr,
                orElse: () => AmenityType.wifi, // default fallback
              );
            })
            .toList();
      } else {
        // Return default amenities if API fails
        return AmenityType.values;
      }
    } catch (e) {
      // Return default amenities if API fails
      return AmenityType.values;
    }
  }

  /// Get available property types for filtering
  Future<List<PropertyType>> getAvailablePropertyTypes() async {
    try {
      final response = await _client.get(
        Uri.parse('$_baseUrl/properties/types'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> types = data['data'] ?? [];
        
        return types
            .map((type) {
              final typeStr = type.toString();
              return PropertyType.values.firstWhere(
                (propType) => propType.value == typeStr,
                orElse: () => PropertyType.house, // default fallback
              );
            })
            .toList();
      } else {
        // Return default property types if API fails
        return PropertyType.values;
      }
    } catch (e) {
      // Return default property types if API fails
      return PropertyType.values;
    }
  }

  /// Get location suggestions based on query
  Future<List<String>> getLocationSuggestions({
    required String query,
    int limit = 5,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/locations/suggestions').replace(
        queryParameters: {
          'query': query,
          'limit': limit.toString(),
        },
      );

      final response = await _client.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> locations = data['data'] ?? [];
        
        return locations.map((location) => location.toString()).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  void dispose() {
    _client.close();
  }
}