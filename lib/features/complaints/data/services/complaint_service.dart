import '../../../../core/utils/http_service.dart';
import '../../../../core/utils/api_response.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/complaint_models.dart';

/// Service for managing complaints in the WillingHost BNB Management System
class ComplaintService {
  final HttpService _httpService;

  ComplaintService(this._httpService);

  /// Get all complaints
  Future<ApiResponse<List<Complaint>>> getComplaints({
    int page = 1,
    int limit = 10,
    ComplaintStatus? status,
    ComplaintCategory? category,
    ComplaintPriority? priority,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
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

      final response = await _httpService.get(
        '/api/complaints',
        queryParameters: queryParams,
      );

      final complaints = (response['data']['complaints'] as List)
          .map((json) => Complaint.fromJson(json))
          .toList();

      return ApiResponse.success(
        message: 'Complaints loaded successfully',
        data: complaints,
      );
    } catch (e) {
      throw ApiException(message: 'Failed to fetch complaints: $e');
    }
  }

  /// Get complaint by ID
  Future<ApiResponse<Complaint>> getComplaint(int id) async {
    try {
      final response = await _httpService.get('/api/complaints/$id');

      final complaint = Complaint.fromJson(response['data']['complaint']);
      return ApiResponse.success(
        message: 'Complaint loaded successfully',
        data: complaint,
      );
    } catch (e) {
      throw ApiException(message: 'Failed to get complaint details: $e');
    }
  }

  /// Create a new complaint
  Future<ApiResponse<Complaint>> createComplaint({
    required String title,
    required String description,
    required ComplaintCategory category,
    required ComplaintPriority priority,
    String? bnbId,
    List<String>? attachments,
  }) async {
    try {
      final data = {
        'title': title,
        'description': description,
        'category': category.name,
        'priority': priority.name,
        if (bnbId != null) 'bnb_id': bnbId,
        if (attachments != null) 'attachments': attachments,
      };
      
      final response = await _httpService.post('/api/complaints', data: data);

      final complaint = Complaint.fromJson(response['data']['complaint']);
      return ApiResponse.success(
        message: 'Complaint created successfully',
        data: complaint,
      );
    } catch (e) {
      throw ApiException(message: 'Failed to create complaint: $e');
    }
  }

  /// Update complaint
  Future<ApiResponse<Complaint>> updateComplaint(int id, Map<String, dynamic> data) async {
    try {
      final response = await _httpService.put('/api/complaints/$id', data: data);

      final complaint = Complaint.fromJson(response['data']['complaint']);
      return ApiResponse.success(
        message: 'Complaint updated successfully',
        data: complaint,
      );
    } catch (e) {
      throw ApiException(message: 'Failed to update complaint: $e');
    }
  }

  /// Delete complaint
  Future<ApiResponse<void>> deleteComplaint(int id) async {
    try {
      await _httpService.delete('/api/complaints/$id');

      return ApiResponse.success(
        message: 'Complaint deleted successfully',
      );
    } catch (e) {
      throw ApiException(message: 'Failed to delete complaint: $e');
    }
  }

  /// Get complaint statistics
  Future<ApiResponse<ComplaintStats>> getComplaintStats() async {
    try {
      final response = await _httpService.get('/api/complaints/stats');

      final stats = ComplaintStats.fromJson(response['data']['stats']);
      return ApiResponse.success(
        message: 'Complaint stats loaded successfully',
        data: stats,
      );
    } catch (e) {
      throw ApiException(message: 'Failed to fetch complaint stats: $e');
    }
  }

  /// Update complaint status
  Future<ApiResponse<Complaint>> updateComplaintStatus(
    int id, 
    ComplaintStatus status, {
    String? resolution,
  }) async {
    try {
      final data = {'status': status.name};
      if (resolution != null) {
        data['resolution'] = resolution;
      }
      
      final response = await _httpService.put(
        '/api/complaints/$id/status',
        data: data,
      );

      final complaint = Complaint.fromJson(response['data']['complaint']);
      return ApiResponse.success(
        message: 'Complaint status updated successfully',
        data: complaint,
      );
    } catch (e) {
      throw ApiException(message: 'Failed to update complaint status: $e');
    }
  }

  /// Add response to complaint
  Future<ApiResponse<Complaint>> addComplaintResponse(int id, String response) async {
    try {
      final result = await _httpService.post(
        '/api/complaints/$id/responses',
        data: {'response': response},
      );

      final complaint = Complaint.fromJson(result['data']['complaint']);
      return ApiResponse.success(
        message: 'Response added successfully',
        data: complaint,
      );
    } catch (e) {
      throw ApiException(message: 'Failed to add complaint response: $e');
    }
  }
}
