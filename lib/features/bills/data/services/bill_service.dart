import 'package:dio/dio.dart';
import '../../../../core/utils/http_service.dart';
import '../../../../core/utils/api_response.dart';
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
      if (type != null) {
        queryParams['type'] = type.name;
      }

      final response = await _httpService.dio.get(
        '/bills',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final billsData = response.data['data']['bills'] as List;
        final bills = billsData.map((json) => Bill.fromJson(json)).toList();
        
        return ApiResponse(
          message: 'Bills loaded successfully',
          data: bills,
        );
      } else {
        return ApiResponse(
          success: false,
          message: response.data['message'] ?? 'Failed to load bills',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        message: e.response?.data['message'] ?? 'Failed to load bills',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'An unexpected error occurred: $e',
      );
    }
  }

  /// Get a specific bill by ID
  Future<ApiResponse<Bill>> getBill(int billId) async {
    try {
      final response = await _httpService.dio.get('/bills/$billId');

      if (response.statusCode == 200) {
        final bill = Bill.fromJson(response.data['data']);
        return ApiResponse(
          message: 'Bill loaded successfully',
          data: bill,
        );
      } else {
        return ApiResponse(
          success: false,
          message: response.data['message'] ?? 'Failed to load bill',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        message: e.response?.data['message'] ?? 'Failed to load bill',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'An unexpected error occurred: $e',
      );
    }
  }

  /// Pay a bill
  Future<ApiResponse<Bill>> payBill(int billId, {
    required String paymentMethod,
    String? transactionId,
  }) async {
    try {
      final response = await _httpService.dio.post('/bills/$billId/pay', data: {
        'payment_method': paymentMethod,
        'transaction_id': transactionId,
      });

      if (response.statusCode == 200) {
        final bill = Bill.fromJson(response.data['data']);
        return ApiResponse(
          message: 'Bill paid successfully',
          data: bill,
        );
      } else {
        return ApiResponse(
          success: false,
          message: response.data['message'] ?? 'Failed to pay bill',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        message: e.response?.data['message'] ?? 'Failed to pay bill',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'An unexpected error occurred: $e',
      );
    }
  }

  /// Get bill summary/statistics
  Future<ApiResponse<BillSummary>> getBillSummary() async {
    try {
      final response = await _httpService.dio.get('/bills/summary');

      if (response.statusCode == 200) {
        final summary = BillSummary.fromJson(response.data['data']);
        return ApiResponse(
          message: 'Bill summary loaded successfully',
          data: summary,
        );
      } else {
        return ApiResponse(
          success: false,
          message: response.data['message'] ?? 'Failed to load bill summary',
        );
      }
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        message: e.response?.data['message'] ?? 'Failed to load bill summary',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'An unexpected error occurred: $e',
      );
    }
  }
}

/// Bill summary model for dashboard statistics
class BillSummary {
  final int totalBills;
  final int pendingBills;
  final int paidBills;
  final int overdueBills;
  final double totalAmount;
  final double pendingAmount;
  final double paidAmount;
  final double overdueAmount;

  const BillSummary({
    required this.totalBills,
    required this.pendingBills,
    required this.paidBills,
    required this.overdueBills,
    required this.totalAmount,
    required this.pendingAmount,
    required this.paidAmount,
    required this.overdueAmount,
  });

  factory BillSummary.fromJson(Map<String, dynamic> json) {
    return BillSummary(
      totalBills: json['total_bills'] as int,
      pendingBills: json['pending_bills'] as int,
      paidBills: json['paid_bills'] as int,
      overdueBills: json['overdue_bills'] as int,
      totalAmount: (json['total_amount'] as num).toDouble(),
      pendingAmount: (json['pending_amount'] as num).toDouble(),
      paidAmount: (json['paid_amount'] as num).toDouble(),
      overdueAmount: (json['overdue_amount'] as num).toDouble(),
    );
  }
}