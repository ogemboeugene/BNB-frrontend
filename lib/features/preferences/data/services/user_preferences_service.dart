import 'dart:convert';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/api_client.dart';
import '../../../auth/data/services/auth_service.dart';
import '../models/user_preferences.dart';

/// Service for managing user preferences
class UserPreferencesService {
  final ApiClient _apiClient;
  final AuthService _authService;

  UserPreferencesService({
    ApiClient? apiClient,
    AuthService? authService,
  })  : _apiClient = apiClient ?? ApiClient.instance,
        _authService = authService ?? AuthService.instance;

  /// Get user preferences
  Future<UserPreferences> getUserPreferences() async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw ApiException(message: 'Authentication required', statusCode: 401);
      }

      final response = await _apiClient.get(
        '/user/preferences',
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return UserPreferences.fromJson(data['data']);
      } else if (response.statusCode == 404) {
        // If preferences don't exist, create default ones
        return await _createDefaultPreferences();
      } else {
        throw ApiException(
          message: 'Failed to load user preferences',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Update user preferences
  Future<UserPreferences> updateUserPreferences(
    UserPreferencesUpdateRequest request,
  ) async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw ApiException(message: 'Authentication required', statusCode: 401);
      }

      final response = await _apiClient.put(
        '/user/preferences',
        body: json.encode(request.toJson()),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return UserPreferences.fromJson(data['data']);
      } else if (response.statusCode == 400) {
        final data = json.decode(response.body);
        throw ApiException(message: data['message'] ?? 'Invalid preferences data', statusCode: 400);
      } else {
        throw ApiException(
          message: 'Failed to update user preferences',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Reset preferences to default
  Future<UserPreferences> resetPreferences() async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw ApiException(message: 'Authentication required', statusCode: 401);
      }

      final response = await _apiClient.post(
        '/user/preferences/reset',
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return UserPreferences.fromJson(data['data']);
      } else {
        throw ApiException(
          message: 'Failed to reset preferences',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Get available timezones
  Future<List<String>> getAvailableTimezones() async {
    try {
      final response = await _apiClient.get('/user/preferences/timezones');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<String>.from(data['data']);
      } else {
        // Return default timezones if API fails
        return _getDefaultTimezones();
      }
    } catch (e) {
      // Return default timezones if API fails
      return _getDefaultTimezones();
    }
  }

  /// Get available languages
  Future<List<Map<String, String>>> getAvailableLanguages() async {
    try {
      final response = await _apiClient.get('/user/preferences/languages');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, String>>.from(data['data']);
      } else {
        // Return default languages if API fails
        return _getDefaultLanguages();
      }
    } catch (e) {
      // Return default languages if API fails
      return _getDefaultLanguages();
    }
  }

  /// Get available currencies
  Future<List<Map<String, String>>> getAvailableCurrencies() async {
    try {
      final response = await _apiClient.get('/user/preferences/currencies');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, String>>.from(data['data']);
      } else {
        // Return default currencies if API fails
        return _getDefaultCurrencies();
      }
    } catch (e) {
      // Return default currencies if API fails
      return _getDefaultCurrencies();
    }
  }

  /// Enable two-factor authentication
  Future<Map<String, dynamic>> enableTwoFactor() async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw ApiException(message: 'Authentication required', statusCode: 401);
      }

      final response = await _apiClient.post(
        '/user/two-factor/enable',
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data'];
      } else {
        throw ApiException(
          message: 'Failed to enable two-factor authentication',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Disable two-factor authentication
  Future<bool> disableTwoFactor(String password) async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw ApiException(message: 'Authentication required', statusCode: 401);
      }

      final response = await _apiClient.post(
        '/user/two-factor/disable',
        body: json.encode({'password': password}),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return true;
      } else if (response.statusCode == 400) {
        final data = json.decode(response.body);
        throw ApiException(message: data['message'] ?? 'Invalid password', statusCode: 400);
      } else {
        throw ApiException(
          message: 'Failed to disable two-factor authentication',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Export user data
  Future<String> exportUserData() async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw ApiException(message: 'Authentication required', statusCode: 401);
      }

      final response = await _apiClient.get(
        '/user/export',
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw ApiException(
          message: 'Failed to export user data',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Delete user account
  Future<bool> deleteAccount(String password) async {
    try {
      final token = _authService.authToken;
      if (token == null) {
        throw ApiException(message: 'Authentication required', statusCode: 401);
      }

      final response = await _apiClient.delete(
        '/user/account',
        body: json.encode({'password': password}),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return true;
      } else if (response.statusCode == 400) {
        final data = json.decode(response.body);
        throw ApiException(message: data['message'] ?? 'Invalid password', statusCode: 400);
      } else {
        throw ApiException(
          message: 'Failed to delete account',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  // Private helper methods
  Future<UserPreferences> _createDefaultPreferences() async {
    final user = _authService.currentUser;
    final now = DateTime.now();
    
    return UserPreferences(
      id: 0,
      userId: user?.id ?? 0,
      createdAt: now,
      updatedAt: now,
    );
  }

  List<String> _getDefaultTimezones() {
    return [
      'UTC',
      'America/New_York',
      'America/Chicago',
      'America/Denver',
      'America/Los_Angeles',
      'Europe/London',
      'Europe/Paris',
      'Europe/Berlin',
      'Asia/Tokyo',
      'Asia/Shanghai',
      'Australia/Sydney',
    ];
  }

  List<Map<String, String>> _getDefaultLanguages() {
    return [
      {'code': 'en', 'name': 'English'},
      {'code': 'es', 'name': 'Spanish'},
      {'code': 'fr', 'name': 'French'},
      {'code': 'de', 'name': 'German'},
      {'code': 'it', 'name': 'Italian'},
      {'code': 'pt', 'name': 'Portuguese'},
      {'code': 'zh', 'name': 'Chinese'},
      {'code': 'ja', 'name': 'Japanese'},
      {'code': 'ko', 'name': 'Korean'},
      {'code': 'ar', 'name': 'Arabic'},
    ];
  }

  List<Map<String, String>> _getDefaultCurrencies() {
    return [
      {'code': 'USD', 'name': 'US Dollar', 'symbol': '\$'},
      {'code': 'EUR', 'name': 'Euro', 'symbol': '€'},
      {'code': 'GBP', 'name': 'British Pound', 'symbol': '£'},
      {'code': 'JPY', 'name': 'Japanese Yen', 'symbol': '¥'},
      {'code': 'CAD', 'name': 'Canadian Dollar', 'symbol': 'C\$'},
      {'code': 'AUD', 'name': 'Australian Dollar', 'symbol': 'A\$'},
      {'code': 'CHF', 'name': 'Swiss Franc', 'symbol': 'CHF'},
      {'code': 'CNY', 'name': 'Chinese Yuan', 'symbol': '¥'},
      {'code': 'KRW', 'name': 'Korean Won', 'symbol': '₩'},
      {'code': 'INR', 'name': 'Indian Rupee', 'symbol': '₹'},
    ];
  }
}
