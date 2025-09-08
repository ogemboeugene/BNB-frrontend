import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../config/api_config.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/exceptions/api_exception.dart';
import '../models/support_ticket.dart';

/// Service for managing support tickets
class SupportTicketService {
  static const String _baseUrl = ApiConfig.baseUrl;
  final AuthService _authService = AuthService.instance;

  /// Get headers for authenticated requests
  Future<Map<String, String>> get _authHeaders async {
    final token = _authService.authToken;
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// Get paginated list of user's support tickets
  Future<SupportTicketListResponse> getUserTickets({
    int page = 1,
    int perPage = 15,
    TicketStatus? status,
    TicketPriority? priority,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        if (perPage != 15) 'per_page': perPage.toString(),
        if (status != null) 'status': status.name,
        if (priority != null) 'priority': priority.name,
      };

      final url = Uri.parse('$_baseUrl/support/tickets')
          .replace(queryParameters: queryParams);

      final headers = await _authHeaders;
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['success'] == true) {
          return SupportTicketListResponse.fromJson(responseData);
        } else {
          throw ApiException(
            message: responseData['message'] ?? 'Failed to fetch support tickets',
            statusCode: response.statusCode,
          );
        }
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        throw ApiException(
            message: errorData['message'] ?? 'Failed to fetch support tickets',
            statusCode: response.statusCode,
          );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Create a new support ticket
  Future<SupportTicket> createTicket(SupportTicketRequest request) async {
    try {
      // Validate the request
      final validationErrors = request.validate();
      if (validationErrors.isNotEmpty) {
        throw ApiException(
          message: 'Validation failed',
          data: {'validation': validationErrors},
        );
      }

      final url = Uri.parse('$_baseUrl/support/tickets');
      final headers = await _authHeaders;

      final response = await http.post(
        url,
        headers: headers,
        body: json.encode(request.toJson()),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 201) {
        if (responseData['success'] == true) {
          return SupportTicket.fromJson(responseData['data']);
        } else {
          throw ApiException(
            message: responseData['message'] ?? 'Failed to create support ticket',
            statusCode: response.statusCode,
          );
        }
      } else {
        throw ApiException(
          message: responseData['message'] ?? 'Failed to create support ticket',
          statusCode: response.statusCode,
          data: responseData['errors'],
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Get details of a specific support ticket
  Future<SupportTicket> getTicket(int ticketId) async {
    try {
      final url = Uri.parse('$_baseUrl/support/tickets/$ticketId');
      final headers = await _authHeaders;

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['success'] == true) {
          return SupportTicket.fromJson(responseData['data']);
        } else {
          throw ApiException(
            message: responseData['message'] ?? 'Failed to fetch support ticket',
            statusCode: response.statusCode,
          );
        }
      } else if (response.statusCode == 403) {
        throw ApiException(
            message: 'Unauthorized to view this ticket',
            statusCode: response.statusCode,
          );
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        throw ApiException(
            message: errorData['message'] ?? 'Failed to fetch support ticket',
            statusCode: response.statusCode,
          );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Update an existing support ticket
  Future<SupportTicket> updateTicket(
    int ticketId, 
    SupportTicketUpdateRequest request,
  ) async {
    try {
      final url = Uri.parse('$_baseUrl/support/tickets/$ticketId');
      final headers = await _authHeaders;

      final response = await http.patch(
        url,
        headers: headers,
        body: json.encode(request.toJson()),
      );

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        if (responseData['success'] == true) {
          return SupportTicket.fromJson(responseData['data']);
        } else {
          throw ApiException(
            message: responseData['message'] ?? 'Failed to update support ticket',
            statusCode: response.statusCode,
          );
        }
      } else {
        throw ApiException(
          message: responseData['message'] ?? 'Failed to update support ticket',
          statusCode: response.statusCode,
          data: responseData['errors'],
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Close a support ticket
  Future<SupportTicket> closeTicket(int ticketId, {String? message}) async {
    final request = SupportTicketUpdateRequest(
      status: TicketStatus.closed,
      message: message,
    );
    
    return updateTicket(ticketId, request);
  }

  /// Reopen a support ticket
  Future<SupportTicket> reopenTicket(int ticketId, {String? message}) async {
    final request = SupportTicketUpdateRequest(
      status: TicketStatus.open,
      message: message,
    );
    
    return updateTicket(ticketId, request);
  }

  /// Get ticket statistics for the user
  Future<Map<String, dynamic>> getTicketStats() async {
    try {
      final url = Uri.parse('$_baseUrl/support/tickets/stats');
      final headers = await _authHeaders;

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['success'] == true) {
          return responseData['data'];
        } else {
          throw ApiException(
            message: responseData['message'] ?? 'Failed to fetch ticket statistics',
            statusCode: response.statusCode,
          );
        }
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        throw ApiException(
            message: errorData['message'] ?? 'Failed to fetch ticket statistics',
            statusCode: response.statusCode,
          );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Search tickets by query
  Future<List<SupportTicket>> searchTickets(
    String query, {
    TicketStatus? status,
    TicketPriority? priority,
    TicketCategory? category,
  }) async {
    try {
      final queryParams = <String, String>{
        'q': query,
        if (status != null) 'status': status.name,
        if (priority != null) 'priority': priority.name,
        if (category != null) 'category': category.name,
      };

      final url = Uri.parse('$_baseUrl/support/tickets/search')
          .replace(queryParameters: queryParams);

      final headers = await _authHeaders;
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['success'] == true) {
          final List<dynamic> ticketsData = responseData['data'];
          return ticketsData.map((json) => SupportTicket.fromJson(json)).toList();
        } else {
          throw ApiException(
            message: responseData['message'] ?? 'Failed to search tickets',
            statusCode: response.statusCode,
          );
        }
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        throw ApiException(
            message: errorData['message'] ?? 'Failed to search tickets',
            statusCode: response.statusCode,
          );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }

  /// Get all available ticket categories
  List<TicketCategory> getTicketCategories() {
    return TicketCategory.values;
  }

  /// Get all available ticket priorities
  List<TicketPriority> getTicketPriorities() {
    return TicketPriority.values;
  }

  /// Get all available ticket statuses
  List<TicketStatus> getTicketStatuses() {
    return TicketStatus.values;
  }

  /// Upload attachment for support ticket
  Future<String> uploadAttachment(String filePath) async {
    try {
      final url = Uri.parse('$_baseUrl/support/attachments/upload');
      final headers = await _authHeaders;

      var request = http.MultipartRequest('POST', url);
      request.headers.addAll(headers);
      request.files.add(await http.MultipartFile.fromPath('file', filePath));

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();
      final Map<String, dynamic> responseData = json.decode(responseBody);

      if (response.statusCode == 200) {
        if (responseData['success'] == true) {
          return responseData['data']['url'];
        } else {
          throw ApiException(
            message: responseData['message'] ?? 'Failed to upload attachment',
            statusCode: response.statusCode,
          );
        }
      } else {
        throw ApiException(
            message: responseData['message'] ?? 'Failed to upload attachment',
            statusCode: response.statusCode,
          );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Network error: ${e.toString()}');
    }
  }
}