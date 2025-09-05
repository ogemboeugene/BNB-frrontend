import 'dart:io';
import 'package:dio/dio.dart';
import '../../../../core/utils/http_service.dart';
import '../../../../core/utils/api_response.dart';
import '../models/complaint.dart';

/// Service for complaint-related API operations
class ComplaintService {
  final HttpService _httpService;

  ComplaintService(this._httpService);

  /// Get all complaints for the current user
  Future<ApiResponse<List<Complaint>>> getComplaints({
    ComplaintStatus? status,
    ComplaintCategory? category,
    ComplaintPriority? priority,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };

      if (status != null) {
        queryParams['status'] = status.name;
      }
      if (category != null) {
        queryParams['category'] = category.name;
      }
      if (priority != null) {
        queryParams['priority'] = priority.name;
      }

      final response = await _httpService.dio.get(
        '/complaints',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final complaintsData = response.data['data']['complaints'] as List;
        final complaints = complaintsData.map((json) => Complaint.fromJson(json)).toList();
        
        return ApiResponse(
          message: 'Complaints loaded successfully',
          data: complaints,
        );
      } else {
        return ApiResponse(
          success: false,
          message: response.data['message'] ?? 'Failed to load complaints',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        message: e.response?.data['message'] ?? 'Failed to load complaints',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'An unexpected error occurred: $e',
      );
    }
  }

  /// Get a specific complaint by ID
  Future<ApiResponse<Complaint>> getComplaint(int complaintId) async {
    try {
      final response = await _httpService.dio.get('/complaints/$complaintId');

      if (response.statusCode == 200) {
        final complaint = Complaint.fromJson(response.data['data']);
        return ApiResponse(
          message: 'Complaint loaded successfully',
          data: complaint,
        );
      } else {
        return ApiResponse(
          success: false,
          message: response.data['message'] ?? 'Failed to load complaint',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        message: e.response?.data['message'] ?? 'Failed to load complaint',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'An unexpected error occurred: $e',
      );
    }
  }

  /// Submit a new complaint
  Future<ApiResponse<Complaint>> createComplaint({
    required String title,
    required String description,
    required ComplaintCategory category,
    required ComplaintPriority priority,
    int? bnbId,
    List<File>? attachments,
  }) async {
    try {
      final formData = FormData.fromMap({
        'title': title,
        'description': description,
        'category': category.name,
        'priority': priority.name,
        if (bnbId != null) 'bnb_id': bnbId,
      });

      // Add attachments if provided
      if (attachments != null && attachments.isNotEmpty) {
        for (int i = 0; i < attachments.length; i++) {
          formData.files.add(
            MapEntry(
              'attachments[$i]',
              await MultipartFile.fromFile(
                attachments[i].path,
                filename: 'attachment_$i.jpg',
              ),
            ),
          );
        }
      }

      final response = await _httpService.dio.post('/complaints', data: formData);

      if (response.statusCode == 201) {
        final complaint = Complaint.fromJson(response.data['data']);
        return ApiResponse(
          message: 'Complaint submitted successfully',
          data: complaint,
        );
      } else {
        return ApiResponse(
          success: false,
          message: response.data['message'] ?? 'Failed to submit complaint',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        message: e.response?.data['message'] ?? 'Failed to submit complaint',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'An unexpected error occurred: $e',
      );
    }
  }

  /// Update complaint status (usually done by admin)
  Future<ApiResponse<Complaint>> updateComplaintStatus(
    int complaintId,
    ComplaintStatus status,
    {String? resolution}
  ) async {
    try {
      final response = await _httpService.dio.put('/complaints/$complaintId/status', data: {
        'status': status.name,
        if (resolution != null) 'resolution': resolution,
      });

      if (response.statusCode == 200) {
        final complaint = Complaint.fromJson(response.data['data']);
        return ApiResponse(
          message: 'Complaint status updated successfully',
          data: complaint,
        );
      } else {
        return ApiResponse(
          success: false,
          message: response.data['message'] ?? 'Failed to update complaint status',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        message: e.response?.data['message'] ?? 'Failed to update complaint status',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'An unexpected error occurred: $e',
      );
    }
  }

  /// Get complaint statistics
  Future<ApiResponse<ComplaintStats>> getComplaintStats() async {
    try {
      final response = await _httpService.dio.get('/complaints/stats');

      if (response.statusCode == 200) {
        final stats = ComplaintStats.fromJson(response.data['data']);
        return ApiResponse(
          message: 'Complaint stats loaded successfully',
          data: stats,
        );
      } else {
        return ApiResponse(
          success: false,
          message: response.data['message'] ?? 'Failed to load complaint stats',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        message: e.response?.data['message'] ?? 'Failed to load complaint stats',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'An unexpected error occurred: $e',
      );
    }
  }
}

/// Complaint statistics model
class ComplaintStats {
  final int totalComplaints;
  final int openComplaints;
  final int inProgressComplaints;
  final int resolvedComplaints;
  final int closedComplaints;
  final double averageResolutionTime; // in hours

  const ComplaintStats({
    required this.totalComplaints,
    required this.openComplaints,
    required this.inProgressComplaints,
    required this.resolvedComplaints,
    required this.closedComplaints,
    required this.averageResolutionTime,
  });

  factory ComplaintStats.fromJson(Map<String, dynamic> json) {
    return ComplaintStats(
      totalComplaints: json['total_complaints'] as int,
      openComplaints: json['open_complaints'] as int,
      inProgressComplaints: json['in_progress_complaints'] as int,
      resolvedComplaints: json['resolved_complaints'] as int,
      closedComplaints: json['closed_complaints'] as int,
      averageResolutionTime: (json['average_resolution_time'] as num).toDouble(),
    );
  }
}