import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import '../../data/models/user.dart';
import '../../data/services/auth_service.dart';
import '../../../../core/utils/api_response.dart';

/// Authentication state management provider
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService.instance;
  final Logger _logger = Logger();

  // State variables
  User? _currentUser;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;
  bool _rememberMe = false;

  // Getters
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get errorMessage => _errorMessage;
  bool get rememberMe => _rememberMe;
  bool get isAuthenticated => _currentUser != null;

  // Role-based getters
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isCaretaker => _currentUser?.isCaretaker ?? false;
  bool get isTenant => _currentUser?.isTenant ?? false;
  bool get hasElevatedPrivileges => _currentUser?.hasElevatedPrivileges ?? false;

  /// Initialize auth provider and load stored authentication
  Future<void> initialize() async {
    if (_isInitialized) return;

    _setLoading(true);
    try {
      await _authService.init();
      _currentUser = _authService.currentUser;
      _rememberMe = await _authService.isRememberMeEnabled;
      
      _logger.d('AuthProvider initialized - User: ${_currentUser?.email}');
      _isInitialized = true;
      _clearError();
    } catch (e) {
      _logger.e('AuthProvider initialization failed: $e');
      _setError('Failed to initialize authentication');
    } finally {
      _setLoading(false);
    }
  }

  /// Login user with email and password
  Future<bool> login(String email, String password, {bool rememberMe = false}) async {
    _setLoading(true);
    _clearError();

    try {
      final request = LoginRequest(
        email: email.trim(),
        password: password,
        rememberMe: rememberMe,
      );

      final response = await _authService.login(request);

      if (response.success && response.data != null) {
        _currentUser = response.data!.user;
        _rememberMe = rememberMe;
        _logger.d('Login successful: ${_currentUser?.email}');
        _notifyListeners();
        return true;
      } else {
        _setError(response.message ?? 'Login failed');
        return false;
      }
    } catch (e) {
      _logger.e('Login error: $e');
      _setError('Login failed. Please try again.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Register new user account
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String role = 'tenant',
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final request = RegisterRequest(
        name: name.trim(),
        email: email.trim(),
        password: password,
        passwordConfirmation: passwordConfirmation,
        role: role,
      );

      final response = await _authService.register(request);

      if (response.success && response.data != null) {
        _currentUser = response.data!.user;
        _logger.d('Registration successful: ${_currentUser?.email}');
        _notifyListeners();
        return true;
      } else {
        _setError(response.message ?? 'Registration failed');
        return false;
      }
    } catch (e) {
      _logger.e('Registration error: $e');
      _setError('Registration failed. Please try again.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Logout current user
  Future<void> logout() async {
    _setLoading(true);
    try {
      await _authService.logout();
      _currentUser = null;
      _rememberMe = false;
      _logger.d('Logout successful');
      _clearError();
      _notifyListeners();
    } catch (e) {
      _logger.e('Logout error: $e');
      // Even if logout fails on server, clear local state
      _currentUser = null;
      _rememberMe = false;
      _notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  /// Refresh authentication token
  Future<bool> refreshToken() async {
    try {
      final response = await _authService.refreshToken();
      
      if (response.success && response.data != null) {
        _currentUser = response.data!.user;
        _logger.d('Token refresh successful');
        _clearError();
        _notifyListeners();
        return true;
      } else {
        _logger.w('Token refresh failed, logging out');
        await logout();
        return false;
      }
    } catch (e) {
      _logger.e('Token refresh error: $e');
      await logout();
      return false;
    }
  }

  /// Load user profile from server
  Future<bool> loadProfile() async {
    if (!isAuthenticated) return false;

    _setLoading(true);
    try {
      final response = await _authService.getProfile();
      
      if (response.success && response.data != null) {
        _currentUser = response.data!;
        _logger.d('Profile loaded successfully');
        _clearError();
        _notifyListeners();
        return true;
      } else {
        _setError(response.message ?? 'Failed to load profile');
        return false;
      }
    } catch (e) {
      _logger.e('Load profile error: $e');
      _setError('Failed to load profile');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Update user profile
  Future<bool> updateProfile({
    String? name,
    String? email,
    String? profileImageUrl,
  }) async {
    if (!isAuthenticated) return false;

    _setLoading(true);
    _clearError();

    try {
      final request = UpdateProfileRequest(
        name: name?.trim(),
        email: email?.trim(),
        profileImageUrl: profileImageUrl,
      );

      final response = await _authService.updateProfile(request);

      if (response.success && response.data != null) {
        _currentUser = response.data!;
        _logger.d('Profile updated successfully');
        _notifyListeners();
        return true;
      } else {
        _setError(response.message ?? 'Failed to update profile');
        return false;
      }
    } catch (e) {
      _logger.e('Update profile error: $e');
      _setError('Failed to update profile');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Change user password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    if (!isAuthenticated) return false;

    _setLoading(true);
    _clearError();

    try {
      final request = ChangePasswordRequest(
        currentPassword: currentPassword,
        newPassword: newPassword,
        newPasswordConfirmation: newPasswordConfirmation,
      );

      final response = await _authService.changePassword(request);

      if (response.success) {
        _logger.d('Password changed successfully');
        _clearError();
        return true;
      } else {
        _setError(response.message ?? 'Failed to change password');
        return false;
      }
    } catch (e) {
      _logger.e('Change password error: $e');
      _setError('Failed to change password');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Update profile image
  Future<bool> updateProfileImage(String imageUrl) async {
    return await updateProfile(profileImageUrl: imageUrl);
  }

  /// Check if user has specific role
  bool hasRole(String role) {
    return _currentUser?.role.toLowerCase() == role.toLowerCase();
  }

  /// Get user display name
  String get userDisplayName => _currentUser?.displayName ?? 'User';

  /// Get user initials for avatar
  String get userInitials => _currentUser?.initials ?? 'U';

  /// Get formatted user role
  String get userRole => _currentUser?.formattedRole ?? 'Unknown';

  /// Check if email is verified
  bool get isEmailVerified => _currentUser?.isEmailVerified ?? false;

  /// Get last login time
  Future<DateTime?> get lastLoginTime => _authService.lastLoginTime;

  /// Set loading state
  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      _notifyListeners();
    }
  }

  /// Set error message
  void _setError(String message) {
    _errorMessage = message;
    _logger.e('AuthProvider error: $message');
    _notifyListeners();
  }

  /// Clear error message
  void _clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      _notifyListeners();
    }
  }

  /// Notify listeners with debug info
  void _notifyListeners() {
    notifyListeners();
    _logger.d('AuthProvider state updated - Authenticated: $isAuthenticated');
  }

  /// Clear all authentication state (for testing)
  @visibleForTesting
  void clearState() {
    _currentUser = null;
    _isLoading = false;
    _errorMessage = null;
    _rememberMe = false;
    _notifyListeners();
  }

  @override
  void dispose() {
    _logger.d('AuthProvider disposed');
    super.dispose();
  }
}