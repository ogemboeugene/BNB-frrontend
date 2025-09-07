class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final List<String>? errors;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    return ApiResponse<T>(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: fromJsonT != null && json['data'] != null 
          ? fromJsonT(json['data']) 
          : json['data'],
      errors: json['errors'] != null 
          ? List<String>.from(json['errors'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data,
      'errors': errors,
    };
  }
}

class PaginatedApiResponse<T> extends ApiResponse<List<T>> {
  final int? currentPage;
  final int? lastPage;
  final int? perPage;
  final int? total;
  final String? nextPageUrl;
  final String? prevPageUrl;

  PaginatedApiResponse({
    required super.success,
    required super.message,
    super.data,
    super.errors,
    this.currentPage,
    this.lastPage,
    this.perPage,
    this.total,
    this.nextPageUrl,
    this.prevPageUrl,
  });

  factory PaginatedApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic) fromJsonT,
  ) {
    List<T>? dataList;
    if (json['data'] != null) {
      if (json['data']['data'] != null) {
        // Laravel pagination format
        dataList = (json['data']['data'] as List)
            .map((item) => fromJsonT(item))
            .toList();
      } else if (json['data'] is List) {
        // Simple list format
        dataList = (json['data'] as List)
            .map((item) => fromJsonT(item))
            .toList();
      }
    }

    return PaginatedApiResponse<T>(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: dataList,
      errors: json['errors'] != null 
          ? List<String>.from(json['errors'])
          : null,
      currentPage: json['data']?['current_page'],
      lastPage: json['data']?['last_page'],
      perPage: json['data']?['per_page'],
      total: json['data']?['total'],
      nextPageUrl: json['data']?['next_page_url'],
      prevPageUrl: json['data']?['prev_page_url'],
    );
  }
}
