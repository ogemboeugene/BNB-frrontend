import 'package:flutter/foundation.dart';
import '../../data/models/user.dart';
import '../../../../config/api_config.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../services/token_service.dart';
import '../../../../utils/error_handler.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;
  bool _rememberMe = false;
  bool _isInitialized = false;

  // Getters
  User? get currentUser => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _error;
  bool get isAuthenticated => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;
  bool get isCaretaker => _user?.isCaretaker ?? false;
  bool get isTenant => _user?.isTenant ?? false;
  bool get hasElevatedPrivileges => isAdmin || isCaretaker;
  bool get rememberMe => _rememberMe;
  bool get isRememberMeEnabled => _rememberMe;
  bool get isInitialized => _isInitialized;
  
  // User display info
  String get userDisplayName => _user?.displayName ?? 'Guest';
  String get userInitials => _user?.initials ?? 'G';
  String get userRole => _user?.formattedRole ?? 'guest';

  // Initialize (check if already logged in)
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    if (await TokenService.hasToken()) {
      try {
        _user = await _getProfile();
        notifyListeners();
      } catch (error) {
        // Token might be expired, remove it
        await TokenService.removeToken();
      }
    }
    _isInitialized = true;
  }

  // Login
  Future<bool> login(String email, String password, {bool rememberMe = false}) async {
    _setLoading(true);
    _clearError();
    _rememberMe = rememberMe;

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'email': email,
          'password': password,
        }),
      ).timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        await TokenService.saveToken(data['data']['access_token']);
        _user = User.fromJson(data['data']['user']);
        notifyListeners();
        return true;
      } else {
        throw Exception('Login failed');
      }
    } catch (error) {
      _setError(ErrorHandler.getErrorMessage(error));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Logout
  Future<bool> logout() async {
    _setLoading(true);
    _clearError();

    try {
      final token = await TokenService.getToken();
      if (token != null) {
        await http.post(
          Uri.parse('${ApiConfig.baseUrl}/auth/logout'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ).timeout(ApiConfig.timeout);
      }
      
      // Clear local data regardless of API call result
      await TokenService.removeToken();
      _user = null;
      _rememberMe = false;
      notifyListeners();
      return true;
    } catch (error) {
      // Even if API call fails, clear local data
      await TokenService.removeToken();
      _user = null;
      _rememberMe = false;
      notifyListeners();
      return true; // Return true because local logout succeeded
    } finally {
      _setLoading(false);
    }
  }

  // Register
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/register'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        }),
      ).timeout(ApiConfig.timeout);

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        await TokenService.saveToken(data['data']['access_token']);
        _user = User.fromJson(data['data']['user']);
        notifyListeners();
        return true;
      } else {
        throw Exception('Registration failed');
      }
    } catch (error) {
      _setError(ErrorHandler.getErrorMessage(error));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Get Profile
  Future<User> _getProfile() async {
    final token = await TokenService.getToken();
    
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/auth/profile'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    ).timeout(ApiConfig.timeout);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return User.fromJson(data['data']['user']);
    } else {
      throw Exception('Failed to get profile');
    }
  }

  // Private methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }
}
