import '../../../../core/utils/http_service.dart';
import '../../../../models/api_response.dart';
import '../models/bill.dart';

/// Service for bill-related API operations
class BillService {
  final HttpService _httpService;

  BillService(this._httpService);

  /// Get all bills for the current user
  Future<ApiResponse<List<Bill>>> getBills({
    BillStatus? status,
    BillType? type,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (status != null) {
        queryParams['status'] = status.name;
      }

      if (type != null) {
        queryParams['type'] = type.name;
      }

      final response = await _httpService.get(
        '/bills',
        queryParameters: queryParams,
      );

      return ApiResponse(
        success: true,
        message: 'Bills loaded successfully',
        data: (response['data']['bills'] as List)
            .map((json) => Bill.fromJson(json))
            .toList(),
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to load bills: $e',
      );
    }
  }

  /// Get bill by ID
  Future<ApiResponse<Bill>> getBillById(int billId) async {
    try {
      final response = await _httpService.get('/bills/$billId');

      final bill = Bill.fromJson(response['data']);
      return ApiResponse(
        success: true,
        message: 'Bill loaded successfully',
        data: bill,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to load bill: $e',
      );
    }
  }

  /// Create a new bill
  Future<ApiResponse<Bill>> createBill(Map<String, dynamic> billData) async {
    try {
      final response = await _httpService.post('/bills', data: billData);

      final bill = Bill.fromJson(response['data']);
      return ApiResponse(
        success: true,
        message: 'Bill created successfully',
        data: bill,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to create bill: $e',
      );
    }
  }

  /// Update bill
  Future<ApiResponse<Bill>> updateBill(int billId, Map<String, dynamic> billData) async {
    try {
      final response = await _httpService.put('/bills/$billId', data: billData);

      final bill = Bill.fromJson(response['data']);
      return ApiResponse(
        success: true,
        message: 'Bill updated successfully',
        data: bill,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to update bill: $e',
      );
    }
  }

  /// Mark bill as paid
  Future<ApiResponse<Bill>> markAsPaid(int billId, {String? paymentMethod, String? transactionId}) async {
    try {
      final response = await _httpService.put('/bills/$billId/pay', data: {
        if (paymentMethod != null) 'payment_method': paymentMethod,
        if (transactionId != null) 'transaction_id': transactionId,
      });

      final bill = Bill.fromJson(response['data']);
      return ApiResponse(
        success: true,
        message: 'Bill marked as paid successfully',
        data: bill,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to mark bill as paid: $e',
      );
    }
  }

  /// Delete bill
  Future<ApiResponse<void>> deleteBill(int billId) async {
    try {
      await _httpService.delete('/bills/$billId');

      return ApiResponse(
        success: true,
        message: 'Bill deleted successfully',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to delete bill: $e',
      );
    }
  }

  /// Get bill summary/statistics
  Future<ApiResponse<Map<String, dynamic>>> getBillSummary() async {
    try {
      final response = await _httpService.get('/bills/summary');

      return ApiResponse(
        success: true,
        message: 'Bill summary loaded successfully',
        data: response['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to load bill summary: $e',
      );
    }
  }

  /// Get overdue bills
  Future<ApiResponse<List<Bill>>> getOverdueBills() async {
    try {
      final response = await _httpService.get('/bills/overdue');

      return ApiResponse(
        success: true,
        message: 'Overdue bills loaded successfully',
        data: (response['data']['bills'] as List)
            .map((json) => Bill.fromJson(json))
            .toList(),
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to load overdue bills: $e',
      );
    }
  }

  /// Get upcoming bills (due soon)
  Future<ApiResponse<List<Bill>>> getUpcomingBills({int daysAhead = 7}) async {
    try {
      final response = await _httpService.get('/bills/upcoming', queryParameters: {
        'days_ahead': daysAhead.toString(),
      });

      return ApiResponse(
        success: true,
        message: 'Upcoming bills loaded successfully',
        data: (response['data']['bills'] as List)
            .map((json) => Bill.fromJson(json))
            .toList(),
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to load upcoming bills: $e',
      );
    }
  }
}
