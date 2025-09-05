import 'dart:convert';
import 'package:logger/logger.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/http_service.dart';
import '../../../../core/utils/storage_service.dart';
import '../../../../core/utils/api_response.dart';
import '../models/user.dart';

/// Authentication service for handling user login, registration, and session management
class AuthService {
  static AuthService? _instance;
  static AuthService get instance => _instance ??= AuthService._internal();

  final HttpService _httpService = HttpService.instance;
  final StorageService _storageService = StorageService.instance;
  final Logger _logger = Logger();

  User? _currentUser;
  String? _authToken;

  AuthService._internal();

  /// Initialize auth service and load stored authentication data
  Future<void> init() async {
    await _storageService.init();
    await _loadStoredAuth();
    _logger.d('AuthService initialized');
  }

  /// Load stored authentication data from local storage
  Future<void> _loadStoredAuth() async {
    try {
      // Load auth token
      _authToken = await _storageService.getAuthToken();
      
      if (_authToken != null) {
        // Set token in HTTP service
        _httpService.setAuthToken(_authToken!);
        
        // Load user data
        final userDataString = await _storageService.getUserData();
        if (userDataString != null) {
          _currentUser = User.fromJsonString(userDataString);
          _logger.d('Restored user session: ${_currentUser?.email}');
        }
      }
    } catch (e) {
      _logger.e('Error loading stored auth: $e');
      await clearAuth();
    }
  }

  /// Login user with email and password
  Future<ApiResponse<AuthResponse>> login(LoginRequest request) async {
    try {
      _logger.d('Attempting login for: ${request.email}');
      
      final response = await _httpService.post(
        AppConstants.loginEndpoint,
        data: request.toJson(),
      );

      final authResponse = AuthResponse.fromJson(response['data']);
      
      // Store authentication data
      await _storeAuthData(authResponse, request.rememberMe);
      
      _logger.d('Login successful for: ${authResponse.user.email}');
      
      return ApiResponse.success(
        data: authResponse,
        message: response['message'] ?? AppConstants.loginSuccessMessage,
      );
    } on ApiException catch (e) {
      _logger.e('Login failed: ${e.message}');
      return ApiResponse.error(
        message: e.message,
        statusCode: e.statusCode,
      );
    } catch (e) {
      _logger.e('Unexpected login error: $e');
      return ApiResponse.error(
        message: AppConstants.genericErrorMessage,
      );
    }
  }

  /// Register new user account
  Future<ApiResponse<AuthResponse>> register(RegisterRequest request) async {
    try {
      _logger.d('Attempting registration for: ${request.email}');
      
      final response = await _httpService.post(
        AppConstants.registerEndpoint,
        data: request.toJson(),
      );

      final authResponse = AuthResponse.fromJson(response['data']);
      
      // Store authentication data (don't remember by default for registration)
      await _storeAuthData(authResponse, false);
      
      _logger.d('Registration successful for: ${authResponse.user.email}');
      
      return ApiResponse.success(
        data: authResponse,
        message: response['message'] ?? AppConstants.registerSuccessMessage,
      );
    } on ValidationException catch (e) {
      _logger.e('Registration validation failed: ${e.message}');
      return ApiResponse.error(
        message: e.message,
        errors: e.errors?.values.expand((e) => e).toList(),
        statusCode: e.statusCode,
      );
    } on ApiException catch (e) {
      _logger.e('Registration failed: ${e.message}');
      return ApiResponse.error(
        message: e.message,
        statusCode: e.statusCode,
      );
    } catch (e) {
      _logger.e('Unexpected registration error: $e');
      return ApiResponse.error(
        message: AppConstants.genericErrorMessage,
      );
    }
  }

  /// Logout user and clear authentication data
  Future<ApiResponse<void>> logout() async {
    try {
      _logger.d('Attempting logout');
      
      // Try to logout from server
      if (_authToken != null) {
        try {
          await _httpService.post(AppConstants.logoutEndpoint);
        } catch (e) {
          // Continue with local logout even if server logout fails
          _logger.w('Server logout failed, continuing with local logout: $e');
        }
      }
      
      // Clear local authentication data
      await clearAuth();
      
      _logger.d('Logout successful');
      
      return ApiResponse.success(
        message: 'Logged out successfully',
      );
    } catch (e) {
      _logger.e('Logout error: $e');
      // Still clear local auth even if there was an error
      await clearAuth();
      return ApiResponse.error(
        message: 'Logout completed with errors',
      );
    }
  }

  /// Refresh authentication token
  Future<ApiResponse<AuthResponse>> refreshToken() async {
    try {
      _logger.d('Attempting token refresh');
      
      if (_authToken == null) {
        throw const UnauthorizedException(message: 'No token to refresh');
      }
      
      final response = await _httpService.post(AppConstants.refreshEndpoint);
      final authResponse = AuthResponse.fromJson(response['data']);
      
      // Update stored authentication data
      final rememberMe = await _storageService.getRememberMe();
      await _storeAuthData(authResponse, rememberMe);
      
      _logger.d('Token refresh successful');
      
      return ApiResponse.success(
        data: authResponse,
        message: 'Token refreshed successfully',
      );
    } on UnauthorizedException catch (e) {
      _logger.e('Token refresh unauthorized: ${e.message}');
      await clearAuth();
      return ApiResponse.error(
        message: e.message,
        statusCode: e.statusCode,
      );
    } on ApiException catch (e) {
      _logger.e('Token refresh failed: ${e.message}');
      return ApiResponse.error(
        message: e.message,
        statusCode: e.statusCode,
      );
    } catch (e) {
      _logger.e('Unexpected token refresh error: $e');
      return ApiResponse.error(
        message: AppConstants.genericErrorMessage,
      );
    }
  }

  /// Get current user profile from server
  Future<ApiResponse<User>> getProfile() async {
    try {
      _logger.d('Fetching user profile');
      
      final response = await _httpService.get(AppConstants.profileEndpoint);
      final user = User.fromJson(response['data']);
      
      // Update current user and store
      _currentUser = user;
      await _storageService.saveUserData(user.toJsonString());
      
      _logger.d('Profile fetched successfully');
      
      return ApiResponse.success(
        data: user,
        message: 'Profile loaded successfully',
      );
    } on ApiException catch (e) {
      _logger.e('Profile fetch failed: ${e.message}');
      return ApiResponse.error(
        message: e.message,
        statusCode: e.statusCode,
      );
    } catch (e) {
      _logger.e('Unexpected profile fetch error: $e');
      return ApiResponse.error(
        message: AppConstants.genericErrorMessage,
      );
    }
  }

  /// Update user profile
  Future<ApiResponse<User>> updateProfile(UpdateProfileRequest request) async {
    try {
      _logger.d('Updating user profile');
      
      final response = await _httpService.put(
        AppConstants.profileEndpoint,
        data: request.toJson(),
      );
      
      final user = User.fromJson(response['data']);
      
      // Update current user and store
      _currentUser = user;
      await _storageService.saveUserData(user.toJsonString());
      
      _logger.d('Profile updated successfully');
      
      return ApiResponse.success(
        data: user,
        message: response['message'] ?? AppConstants.updateSuccessMessage,
      );
    } on ValidationException catch (e) {
      _logger.e('Profile update validation failed: ${e.message}');
      return ApiResponse.error(
        message: e.message,
        errors: e.errors?.values.expand((e) => e).toList(),
        statusCode: e.statusCode,
      );
    } on ApiException catch (e) {
      _logger.e('Profile update failed: ${e.message}');
      return ApiResponse.error(
        message: e.message,
        statusCode: e.statusCode,
      );
    } catch (e) {
      _logger.e('Unexpected profile update error: $e');
      return ApiResponse.error(
        message: AppConstants.genericErrorMessage,
      );
    }
  }

  /// Change user password
  Future<ApiResponse<void>> changePassword(ChangePasswordRequest request) async {
    try {
      _logger.d('Changing user password');
      
      final response = await _httpService.put(
        '${AppConstants.profileEndpoint}/password',
        data: request.toJson(),
      );
      
      _logger.d('Password changed successfully');
      
      return ApiResponse.success(
        message: response['message'] ?? 'Password changed successfully',
      );
    } on ValidationException catch (e) {
      _logger.e('Password change validation failed: ${e.message}');
      return ApiResponse.error(
        message: e.message,
        errors: e.errors?.values.expand((e) => e).toList(),
        statusCode: e.statusCode,
      );
    } on ApiException catch (e) {
      _logger.e('Password change failed: ${e.message}');
      return ApiResponse.error(
        message: e.message,
        statusCode: e.statusCode,
      );
    } catch (e) {
      _logger.e('Unexpected password change error: $e');
      return ApiResponse.error(
        message: AppConstants.genericErrorMessage,
      );
    }
  }

  /// Store authentication data locally
  Future<void> _storeAuthData(AuthResponse authResponse, bool rememberMe) async {
    _currentUser = authResponse.user;
    _authToken = authResponse.token;
    
    // Set token in HTTP service
    _httpService.setAuthToken(_authToken!);
    
    // Store in local storage
    await _storageService.saveAuthToken(_authToken!);
    await _storageService.saveUserData(_currentUser!.toJsonString());
    await _storageService.saveRememberMe(rememberMe);
    await _storageService.saveLastLogin();
    
    _logger.d('Authentication data stored');
  }

  /// Clear all authentication data
  Future<void> clearAuth() async {
    _currentUser = null;
    _authToken = null;
    
    // Clear from HTTP service
    _httpService.clearAuthToken();
    
    // Clear from storage
    await _storageService.removeAuthToken();
    await _storageService.removeUserData();
    
    _logger.d('Authentication data cleared');
  }

  /// Check if user is authenticated
  bool get isAuthenticated => _currentUser != null && _authToken != null;

  /// Get current authenticated user
  User? get currentUser => _currentUser;

  /// Get current auth token
  String? get authToken => _authToken;

  /// Check if user has specific role
  bool hasRole(String role) {
    return _currentUser?.role.toLowerCase() == role.toLowerCase();
  }

  /// Check if user is admin
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  /// Check if user is caretaker
  bool get isCaretaker => _currentUser?.isCaretaker ?? false;

  /// Check if user is tenant
  bool get isTenant => _currentUser?.isTenant ?? false;

  /// Check if user has elevated privileges (admin or caretaker)
  bool get hasElevatedPrivileges => _currentUser?.hasElevatedPrivileges ?? false;

  /// Check if remember me is enabled
  Future<bool> get isRememberMeEnabled => _storageService.getRememberMe();

  /// Get last login time
  Future<DateTime?> get lastLoginTime => _storageService.getLastLogin();
}