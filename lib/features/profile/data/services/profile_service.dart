import '../../../../core/utils/http_service.dart';
import '../../../../models/user_profile.dart';

/// Service for handling profile-related API calls
class ProfileService {
  final HttpService _httpService;

  ProfileService({HttpService? httpService}) : _httpService = httpService ?? HttpService.instance;

  /// Get user profile
  Future<UserProfile> getProfile() async {
    try {
      final response = await _httpService.get('/api/profile');
      return UserProfile.fromJson(response['data']);
    } catch (e) {
      throw Exception('Failed to load profile: $e');
    }
  }

  /// Update user profile
  Future<UserProfile> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _httpService.put('/api/profile', data: data);
      return UserProfile.fromJson(response['data']);
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  /// Upload profile picture
  Future<String> uploadProfilePicture(String imagePath) async {
    try {
      // Simplified upload - in real app would use multipart request
      final response = await _httpService.post(
        '/api/profile/picture',
        data: {'profile_picture': imagePath},
      );
      return response['data']['url'];
    } catch (e) {
      throw Exception('Failed to upload profile picture: $e');
    }
  }

  /// Change password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _httpService.post('/api/profile/change-password', data: {
        'current_password': currentPassword,
        'new_password': newPassword,
      });
    } catch (e) {
      throw Exception('Failed to change password: $e');
    }
  }

  /// Delete account
  Future<void> deleteAccount(String password) async {
    try {
      await _httpService.post('/api/profile/delete', data: {
        'password': password,
      });
    } catch (e) {
      throw Exception('Failed to delete account: $e');
    }
  }
}
