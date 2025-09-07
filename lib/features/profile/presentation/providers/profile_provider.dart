import 'dart:io';
import '../../../../core/utils/base_provider.dart';
import '../../../../models/user_profile.dart';
import '../../data/services/profile_service.dart';

/// Provider for managing user profile state
class ProfileProvider extends BaseProvider {
  final ProfileService _profileService;

  ProfileProvider(this._profileService);

  UserProfile? _profile;
  UserProfile? get profile => _profile;

  String? _error;
  String? get error => _error;

  /// Load user profile
  Future<void> loadProfile() async {
    setLoading(true);
    clearError();

    try {
      final profile = await _profileService.getProfile();
      _profile = profile;
    } catch (e) {
      setError('Failed to load profile: $e');
    } finally {
      setLoading(false);
    }
  }

  /// Update user profile
  Future<bool> updateProfile(Map<String, dynamic> profileData) async {
    setLoading(true);
    clearError();

    try {
      final profile = await _profileService.updateProfile(profileData);
      _profile = profile;
      return true;
    } catch (e) {
      setError('Failed to update profile: $e');
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// Upload profile avatar
  Future<bool> uploadAvatar(File imageFile) async {
    setLoading(true);
    setError("Unknown error occurred");

    try {
      final avatarUrl = await _profileService.uploadProfilePicture(imageFile.path);
      
      // Update profile with new avatar URL
      if (_profile != null) {
        _profile = _profile!.copyWith(profilePicture: avatarUrl);
        notifyListeners();
      }
      return true;
    } catch (e) {
      setError('Failed to upload avatar: $e');
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// Change password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    setLoading(true);
    clearError();

    try {
      await _profileService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return true;
    } catch (e) {
      setError('Failed to change password: $e');
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// Delete account
  Future<bool> deleteAccount(String password) async {
    setLoading(true);
    clearError();

    try {
      await _profileService.deleteAccount(password);
      _profile = null;
      return true;
    } catch (e) {
      setError('Failed to delete account: $e');
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// Logout (clear profile data)
  void logout() {
    _profile = null;
    setError("Unknown error occurred");
    notifyListeners();
  }

  /// Clear all data
  void clear() {
    _profile = null;
    setError("Unknown error occurred");
    setLoading(false);
  }
}
