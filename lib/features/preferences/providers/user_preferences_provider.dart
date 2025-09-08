import 'package:flutter/foundation.dart';
import '../data/models/user_preferences.dart';
import '../data/services/user_preferences_service.dart';

/// Provider for managing user preferences state
class UserPreferencesProvider with ChangeNotifier {
  final UserPreferencesService _preferencesService;

  UserPreferencesProvider({UserPreferencesService? preferencesService})
      : _preferencesService = preferencesService ?? UserPreferencesService();

  // Loading states
  bool _isLoading = false;
  bool _isUpdating = false;
  bool _isResetting = false;

  // Data
  UserPreferences? _preferences;
  List<String> _availableTimezones = [];
  List<Map<String, String>> _availableLanguages = [];
  List<Map<String, String>> _availableCurrencies = [];

  // Error handling
  String? _error;

  // Getters
  bool get isLoading => _isLoading;
  bool get isUpdating => _isUpdating;
  bool get isResetting => _isResetting;
  
  UserPreferences? get preferences => _preferences;
  List<String> get availableTimezones => List.unmodifiable(_availableTimezones);
  List<Map<String, String>> get availableLanguages => List.unmodifiable(_availableLanguages);
  List<Map<String, String>> get availableCurrencies => List.unmodifiable(_availableCurrencies);
  
  String? get error => _error;

  bool get hasPreferences => _preferences != null;

  // Convenience getters for common preferences
  bool get emailNotifications => _preferences?.emailNotifications ?? true;
  bool get pushNotifications => _preferences?.pushNotifications ?? true;
  bool get smsNotifications => _preferences?.smsNotifications ?? false;
  String get themeMode => _preferences?.themeMode ?? 'system';
  String get languageCode => _preferences?.languageCode ?? 'en';
  String get currencyCode => _preferences?.currencyCode ?? 'USD';
  String get dateFormat => _preferences?.dateFormat ?? 'MM/dd/yyyy';
  String get timeFormat => _preferences?.timeFormat ?? '12h';
  bool get twoFactorEnabled => _preferences?.twoFactorEnabled ?? false;

  /// Load user preferences
  Future<void> loadPreferences() async {
    _setLoading(true);
    _clearError();

    try {
      final preferences = await _preferencesService.getUserPreferences();
      _preferences = preferences;
      notifyListeners();
    } catch (e) {
      _setError('Failed to load preferences: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Load available options (timezones, languages, currencies)
  Future<void> loadAvailableOptions() async {
    try {
      final results = await Future.wait([
        _preferencesService.getAvailableTimezones(),
        _preferencesService.getAvailableLanguages(),
        _preferencesService.getAvailableCurrencies(),
      ]);

      _availableTimezones = results[0] as List<String>;
      _availableLanguages = results[1] as List<Map<String, String>>;
      _availableCurrencies = results[2] as List<Map<String, String>>;
      
      notifyListeners();
    } catch (e) {
      // Don't show error for available options, use defaults
      debugPrint('Failed to load available options: $e');
    }
  }

  /// Update user preferences
  Future<bool> updatePreferences(UserPreferencesUpdateRequest request) async {
    _setUpdating(true);
    _clearError();

    try {
      final updatedPreferences = await _preferencesService.updateUserPreferences(request);
      _preferences = updatedPreferences;
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to update preferences: ${e.toString()}');
      return false;
    } finally {
      _setUpdating(false);
    }
  }

  /// Update notification preferences
  Future<bool> updateNotificationPreferences({
    bool? emailNotifications,
    bool? pushNotifications,
    bool? smsNotifications,
    bool? bookingNotifications,
    bool? reviewNotifications,
    bool? marketingNotifications,
  }) async {
    final request = UserPreferencesUpdateRequest(
      emailNotifications: emailNotifications,
      pushNotifications: pushNotifications,
      smsNotifications: smsNotifications,
      bookingNotifications: bookingNotifications,
      reviewNotifications: reviewNotifications,
      marketingNotifications: marketingNotifications,
    );

    return await updatePreferences(request);
  }

  /// Update app preferences
  Future<bool> updateAppPreferences({
    String? themeMode,
    String? languageCode,
    String? currencyCode,
    String? timezone,
    String? dateFormat,
    String? timeFormat,
    String? distanceUnit,
    int? itemsPerPage,
  }) async {
    final request = UserPreferencesUpdateRequest(
      themeMode: themeMode,
      languageCode: languageCode,
      currencyCode: currencyCode,
      timezone: timezone,
      dateFormat: dateFormat,
      timeFormat: timeFormat,
      distanceUnit: distanceUnit,
      itemsPerPage: itemsPerPage,
    );

    return await updatePreferences(request);
  }

  /// Update privacy preferences
  Future<bool> updatePrivacyPreferences({
    String? profileVisibility,
    bool? dataSharing,
    bool? analyticsTracking,
  }) async {
    final request = UserPreferencesUpdateRequest(
      profileVisibility: profileVisibility,
      dataSharing: dataSharing,
      analyticsTracking: analyticsTracking,
    );

    return await updatePreferences(request);
  }

  /// Update security preferences
  Future<bool> updateSecurityPreferences({
    bool? twoFactorEnabled,
    bool? loginAlerts,
    int? sessionTimeout,
  }) async {
    final request = UserPreferencesUpdateRequest(
      twoFactorEnabled: twoFactorEnabled,
      loginAlerts: loginAlerts,
      sessionTimeout: sessionTimeout,
    );

    return await updatePreferences(request);
  }

  /// Update communication preferences
  Future<bool> updateCommunicationPreferences({
    String? preferredContactMethod,
    bool? autoReplyEnabled,
    String? autoReplyMessage,
  }) async {
    final request = UserPreferencesUpdateRequest(
      preferredContactMethod: preferredContactMethod,
      autoReplyEnabled: autoReplyEnabled,
      autoReplyMessage: autoReplyMessage,
    );

    return await updatePreferences(request);
  }

  /// Reset preferences to default
  Future<bool> resetPreferences() async {
    _setResetting(true);
    _clearError();

    try {
      final defaultPreferences = await _preferencesService.resetPreferences();
      _preferences = defaultPreferences;
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to reset preferences: ${e.toString()}');
      return false;
    } finally {
      _setResetting(false);
    }
  }

  /// Enable two-factor authentication
  Future<Map<String, dynamic>?> enableTwoFactor() async {
    _setUpdating(true);
    _clearError();

    try {
      final result = await _preferencesService.enableTwoFactor();
      
      // Update local preferences
      if (_preferences != null) {
        _preferences = _preferences!.copyWith(twoFactorEnabled: true);
        notifyListeners();
      }
      
      return result;
    } catch (e) {
      _setError('Failed to enable two-factor authentication: ${e.toString()}');
      return null;
    } finally {
      _setUpdating(false);
    }
  }

  /// Disable two-factor authentication
  Future<bool> disableTwoFactor(String password) async {
    _setUpdating(true);
    _clearError();

    try {
      final success = await _preferencesService.disableTwoFactor(password);
      
      if (success && _preferences != null) {
        _preferences = _preferences!.copyWith(twoFactorEnabled: false);
        notifyListeners();
      }
      
      return success;
    } catch (e) {
      _setError('Failed to disable two-factor authentication: ${e.toString()}');
      return false;
    } finally {
      _setUpdating(false);
    }
  }

  /// Export user data
  Future<String?> exportUserData() async {
    _setLoading(true);
    _clearError();

    try {
      final data = await _preferencesService.exportUserData();
      return data;
    } catch (e) {
      _setError('Failed to export user data: ${e.toString()}');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Delete user account
  Future<bool> deleteAccount(String password) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await _preferencesService.deleteAccount(password);
      return success;
    } catch (e) {
      _setError('Failed to delete account: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Refresh all data
  Future<void> refresh() async {
    await Future.wait([
      loadPreferences(),
      loadAvailableOptions(),
    ]);
  }

  /// Get currency symbol by code
  String getCurrencySymbol(String currencyCode) {
    final currency = _availableCurrencies
        .firstWhere(
          (c) => c['code'] == currencyCode,
          orElse: () => {'symbol': currencyCode},
        );
    return currency['symbol'] ?? currencyCode;
  }

  /// Get language name by code
  String getLanguageName(String languageCode) {
    final language = _availableLanguages
        .firstWhere(
          (l) => l['code'] == languageCode,
          orElse: () => {'name': languageCode},
        );
    return language['name'] ?? languageCode;
  }

  /// Get timezone display name
  String getTimezoneDisplayName(String timezone) {
    // Convert timezone to readable format
    return timezone.replaceAll('_', ' ').replaceAll('/', ' / ');
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setUpdating(bool updating) {
    _isUpdating = updating;
    notifyListeners();
  }

  void _setResetting(bool resetting) {
    _isResetting = resetting;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  @override
  void dispose() {
    super.dispose();
  }
}