import 'dart:io';
import 'package:dio/dio.dart';
import '../../../../core/utils/http_service.dart';
import '../../../../core/utils/api_response.dart';
import '../models/user_profile.dart';

/// Service for profile-related API operations
class ProfileService {
  final HttpService _httpService;

  ProfileService(this._httpService);

  /// Get user profile
  Future<ApiResponse<UserProfile>> getProfile() async {
    try {
      final response = await _httpService.dio.get('/profile');
      
      if (response.statusCode == 200) {
        final profile = UserProfile.fromJson(response.data['data']);
        return ApiResponse(
          message: 'Profile loaded successfully',
          data: profile,
        );
      } else {
        return ApiResponse(
          success: false,
          message: response.data['message'] ?? 'Failed to load profile',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        message: e.response?.data['message'] ?? 'Failed to load profile',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'An unexpected error occurred: $e',
      );
    }
  }

  /// Update user profile
  Future<ApiResponse<UserProfile>> updateProfile(Map<String, dynamic> profileData) async {
    try {
      final response = await _httpService.dio.put('/profile', data: profileData);
      
      if (response.statusCode == 200) {
        final profile = UserProfile.fromJson(response.data['data']);
        return ApiResponse(
          message: 'Profile updated successfully',
          data: profile,
        );
      } else {
        return ApiResponse(
          success: false,
          message: response.data['message'] ?? 'Failed to update profile',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        message: e.response?.data['message'] ?? 'Failed to update profile',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'An unexpected error occurred: $e',
      );
    }
  }

  /// Upload profile avatar
  Future<ApiResponse<String>> uploadAvatar(File imageFile) async {
    try {
      final formData = FormData.fromMap({
        'avatar': await MultipartFile.fromFile(
          imageFile.path,
          filename: 'avatar.jpg',
        ),
      });

      final response = await _httpService.dio.post(
        '/profile/avatar',
        data: formData,
      );

      if (response.statusCode == 200) {
        final avatarUrl = response.data['data']['avatar_url'] as String;
        return ApiResponse(
          message: 'Avatar uploaded successfully',
          data: avatarUrl,
        );
      } else {
        return ApiResponse(
          success: false,
          message: response.data['message'] ?? 'Failed to upload avatar',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        message: e.response?.data['message'] ?? 'Failed to upload avatar',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'An unexpected error occurred: $e',
      );
    }
  }

  /// Change password
  Future<ApiResponse<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _httpService.dio.put('/profile/password', data: {
        'current_password': currentPassword,
        'new_password': newPassword,
      });

      if (response.statusCode == 200) {
        return ApiResponse(
          message: 'Password changed successfully',
        );
      } else {
        return ApiResponse(
          success: false,
          message: response.data['message'] ?? 'Failed to change password',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        message: e.response?.data['message'] ?? 'Failed to change password',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'An unexpected error occurred: $e',
      );
    }
  }

  /// Delete account
  Future<ApiResponse<void>> deleteAccount(String password) async {
    try {
      final response = await _httpService.dio.delete('/profile', data: {
        'password': password,
      });

      if (response.statusCode == 200) {
        return ApiResponse(
          message: 'Account deleted successfully',
        );
      } else {
        return ApiResponse(
          success: false,
          message: response.data['message'] ?? 'Failed to delete account',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        message: e.response?.data['message'] ?? 'Failed to delete account',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'An unexpected error occurred: $e',
      );
    }
  }
}