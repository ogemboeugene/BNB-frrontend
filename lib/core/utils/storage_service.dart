import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';
import '../constants/app_constants.dart';

/// Local storage utility for managing app data persistence
class StorageService {
  static StorageService? _instance;
  static StorageService get instance => _instance ??= StorageService._internal();

  SharedPreferences? _prefs;
  final Logger _logger = Logger();

  StorageService._internal();

  /// Initialize SharedPreferences
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    _logger.d('StorageService initialized');
  }

  /// Ensure preferences are initialized
  Future<SharedPreferences> get _preferences async {
    if (_prefs == null) {
      await init();
    }
    return _prefs!;
  }

  // ===== STRING OPERATIONS =====

  /// Save string value
  Future<bool> setString(String key, String value) async {
    try {
      final prefs = await _preferences;
      final result = await prefs.setString(key, value);
      _logger.d('Saved string: $key');
      return result;
    } catch (e) {
      _logger.e('Error saving string $key: $e');
      return false;
    }
  }

  /// Get string value
  Future<String?> getString(String key) async {
    try {
      final prefs = await _preferences;
      final value = prefs.getString(key);
      _logger.d('Retrieved string: $key = $value');
      return value;
    } catch (e) {
      _logger.e('Error getting string $key: $e');
      return null;
    }
  }

  // ===== BOOLEAN OPERATIONS =====

  /// Save boolean value
  Future<bool> setBool(String key, bool value) async {
    try {
      final prefs = await _preferences;
      final result = await prefs.setBool(key, value);
      _logger.d('Saved bool: $key = $value');
      return result;
    } catch (e) {
      _logger.e('Error saving bool $key: $e');
      return false;
    }
  }

  /// Get boolean value
  Future<bool> getBool(String key, {bool defaultValue = false}) async {
    try {
      final prefs = await _preferences;
      final value = prefs.getBool(key) ?? defaultValue;
      _logger.d('Retrieved bool: $key = $value');
      return value;
    } catch (e) {
      _logger.e('Error getting bool $key: $e');
      return defaultValue;
    }
  }

  // ===== INTEGER OPERATIONS =====

  /// Save integer value
  Future<bool> setInt(String key, int value) async {
    try {
      final prefs = await _preferences;
      final result = await prefs.setInt(key, value);
      _logger.d('Saved int: $key = $value');
      return result;
    } catch (e) {
      _logger.e('Error saving int $key: $e');
      return false;
    }
  }

  /// Get integer value
  Future<int> getInt(String key, {int defaultValue = 0}) async {
    try {
      final prefs = await _preferences;
      final value = prefs.getInt(key) ?? defaultValue;
      _logger.d('Retrieved int: $key = $value');
      return value;
    } catch (e) {
      _logger.e('Error getting int $key: $e');
      return defaultValue;
    }
  }

  // ===== DOUBLE OPERATIONS =====

  /// Save double value
  Future<bool> setDouble(String key, double value) async {
    try {
      final prefs = await _preferences;
      final result = await prefs.setDouble(key, value);
      _logger.d('Saved double: $key = $value');
      return result;
    } catch (e) {
      _logger.e('Error saving double $key: $e');
      return false;
    }
  }

  /// Get double value
  Future<double> getDouble(String key, {double defaultValue = 0.0}) async {
    try {
      final prefs = await _preferences;
      final value = prefs.getDouble(key) ?? defaultValue;
      _logger.d('Retrieved double: $key = $value');
      return value;
    } catch (e) {
      _logger.e('Error getting double $key: $e');
      return defaultValue;
    }
  }

  // ===== LIST OPERATIONS =====

  /// Save string list
  Future<bool> setStringList(String key, List<String> value) async {
    try {
      final prefs = await _preferences;
      final result = await prefs.setStringList(key, value);
      _logger.d('Saved string list: $key');
      return result;
    } catch (e) {
      _logger.e('Error saving string list $key: $e');
      return false;
    }
  }

  /// Get string list
  Future<List<String>?> getStringList(String key) async {
    try {
      final prefs = await _preferences;
      final value = prefs.getStringList(key);
      _logger.d('Retrieved string list: $key');
      return value;
    } catch (e) {
      _logger.e('Error getting string list $key: $e');
      return null;
    }
  }

  // ===== UTILITY OPERATIONS =====

  /// Remove a key
  Future<bool> remove(String key) async {
    try {
      final prefs = await _preferences;
      final result = await prefs.remove(key);
      _logger.d('Removed key: $key');
      return result;
    } catch (e) {
      _logger.e('Error removing key $key: $e');
      return false;
    }
  }

  /// Check if key exists
  Future<bool> containsKey(String key) async {
    try {
      final prefs = await _preferences;
      final exists = prefs.containsKey(key);
      _logger.d('Key exists: $key = $exists');
      return exists;
    } catch (e) {
      _logger.e('Error checking key $key: $e');
      return false;
    }
  }

  /// Clear all data
  Future<bool> clear() async {
    try {
      final prefs = await _preferences;
      final result = await prefs.clear();
      _logger.d('Cleared all storage');
      return result;
    } catch (e) {
      _logger.e('Error clearing storage: $e');
      return false;
    }
  }

  /// Get all keys
  Future<Set<String>> getAllKeys() async {
    try {
      final prefs = await _preferences;
      final keys = prefs.getKeys();
      _logger.d('Retrieved all keys: ${keys.length} keys');
      return keys;
    } catch (e) {
      _logger.e('Error getting all keys: $e');
      return <String>{};
    }
  }

  // ===== CONVENIENCE METHODS FOR AUTH =====

  /// Save auth token
  Future<bool> saveAuthToken(String token) async {
    return await setString(AppConstants.authTokenKey, token);
  }

  /// Get auth token
  Future<String?> getAuthToken() async {
    return await getString(AppConstants.authTokenKey);
  }

  /// Remove auth token
  Future<bool> removeAuthToken() async {
    return await remove(AppConstants.authTokenKey);
  }

  /// Save user data as JSON string
  Future<bool> saveUserData(String userData) async {
    return await setString(AppConstants.userDataKey, userData);
  }

  /// Get user data
  Future<String?> getUserData() async {
    return await getString(AppConstants.userDataKey);
  }

  /// Remove user data
  Future<bool> removeUserData() async {
    return await remove(AppConstants.userDataKey);
  }

  /// Save remember me preference
  Future<bool> saveRememberMe(bool remember) async {
    return await setBool(AppConstants.rememberMeKey, remember);
  }

  /// Get remember me preference
  Future<bool> getRememberMe() async {
    return await getBool(AppConstants.rememberMeKey);
  }

  /// Save last login timestamp
  Future<bool> saveLastLogin() async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return await setInt(AppConstants.lastLoginKey, timestamp);
  }

  /// Get last login timestamp
  Future<DateTime?> getLastLogin() async {
    final timestamp = await getInt(AppConstants.lastLoginKey);
    return timestamp > 0 ? DateTime.fromMillisecondsSinceEpoch(timestamp) : null;
  }

  // ===== APP SETTINGS =====

  /// Save app theme mode
  Future<bool> saveThemeMode(String mode) async {
    return await setString('theme_mode', mode);
  }

  /// Get app theme mode
  Future<String> getThemeMode() async {
    return await getString('theme_mode') ?? 'light';
  }

  /// Save language preference
  Future<bool> saveLanguage(String language) async {
    return await setString('language', language);
  }

  /// Get language preference
  Future<String> getLanguage() async {
    return await getString('language') ?? 'en';
  }

  /// Save notification preferences
  Future<bool> saveNotificationEnabled(bool enabled) async {
    return await setBool('notifications_enabled', enabled);
  }

  /// Get notification preferences
  Future<bool> getNotificationEnabled() async {
    return await getBool('notifications_enabled', defaultValue: true);
  }

  // ===== CACHE MANAGEMENT =====

  /// Save cache with expiry
  Future<bool> setCacheWithExpiry(String key, String value, Duration expiry) async {
    final expiryTime = DateTime.now().add(expiry).millisecondsSinceEpoch;
    final success1 = await setString('cache_$key', value);
    final success2 = await setInt('cache_expiry_$key', expiryTime);
    return success1 && success2;
  }

  /// Get cache if not expired
  Future<String?> getCacheIfValid(String key) async {
    try {
      final expiryTime = await getInt('cache_expiry_$key');
      final now = DateTime.now().millisecondsSinceEpoch;
      
      if (expiryTime > now) {
        return await getString('cache_$key');
      } else {
        // Cache expired, remove it
        await remove('cache_$key');
        await remove('cache_expiry_$key');
        return null;
      }
    } catch (e) {
      _logger.e('Error getting cache $key: $e');
      return null;
    }
  }

  /// Clear expired caches
  Future<void> clearExpiredCaches() async {
    try {
      final keys = await getAllKeys();
      final now = DateTime.now().millisecondsSinceEpoch;
      
      for (final key in keys) {
        if (key.startsWith('cache_expiry_')) {
          final expiryTime = await getInt(key);
          if (expiryTime <= now) {
            final cacheKey = key.replaceFirst('cache_expiry_', 'cache_');
            await remove(cacheKey);
            await remove(key);
          }
        }
      }
      _logger.d('Cleared expired caches');
    } catch (e) {
      _logger.e('Error clearing expired caches: $e');
    }
  }
}
