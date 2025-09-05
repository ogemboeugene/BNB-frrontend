import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/utils/base_provider.dart';
import '../data/models/user_profile.dart';
import '../data/services/profile_service.dart';

/// Provider for managing user profile state
class ProfileProvider extends BaseProvider {
  final ProfileService _profileService;

  ProfileProvider(this._profileService);

  UserProfile? _profile;
  UserProfile? get profile => _profile;

  /// Load user profile
  Future<void> loadProfile() async {
    setLoading(true);
    setError(null);

    try {
      final response = await _profileService.getProfile();
      
      if (response.success && response.data != null) {
        _profile = response.data;
      } else {
        setError(response.message);
      }
    } catch (e) {
      setError('Failed to load profile: $e');
    } finally {
      setLoading(false);
    }
  }

  /// Update user profile
  Future<bool> updateProfile(Map<String, dynamic> profileData) async {
    setLoading(true);
    setError(null);

    try {
      final response = await _profileService.updateProfile(profileData);
      
      if (response.success && response.data != null) {
        _profile = response.data;
        return true;
      } else {
        setError(response.message);
        return false;
      }
    } catch (e) {
      setError('Failed to update profile: $e');
      return false;
    } finally {
      setLoading(false);
    }
  }

  /// Upload profile avatar
  Future<bool> uploadAvatar(File imageFile) async {
    setLoading(true, silent: true);
    setError(null);

    try {
      final response = await _profileService.uploadAvatar(imageFile);
      
      if (response.success && response.data != null) {
        // Update profile with new avatar URL
        if (_profile != null) {
          _profile = _profile!.copyWith(avatar: response.data);
          notifyListeners();
        }
        return true;
      } else {
        setError(response.message);
        return false;
      }
    } catch (e) {
      setError('Failed to upload avatar: $e');
      return false;
    } finally {
      setLoading(false, silent: true);
    }
  }

  /// Change password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    setLoading(true);
    setError(null);

    try {
      final response = await _profileService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      
      if (response.success) {
        return true;
      } else {
        setError(response.message);
        return false;
      }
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
    setError(null);

    try {
      final response = await _profileService.deleteAccount(password);
      
      if (response.success) {
        _profile = null;
        return true;
      } else {
        setError(response.message);
        return false;
      }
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
    setError(null);
    notifyListeners();
  }

  /// Clear all data
  void clear() {
    _profile = null;
    setError(null);
    setLoading(false);
  }
}