/// Generic API response wrapper for consistent data handling
class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;
  final Map<String, dynamic>? meta;
  final List<String>? errors;
  final int? statusCode;

  const ApiResponse({
    required this.success,
    this.message,
    this.data,
    this.meta,
    this.errors,
    this.statusCode,
  });

  /// Create success response
  factory ApiResponse.success({
    T? data,
    String? message,
    Map<String, dynamic>? meta,
    int? statusCode,
  }) {
    return ApiResponse<T>(
      success: true,
      data: data,
      message: message,
      meta: meta,
      statusCode: statusCode,
    );
  }

  /// Create error response
  factory ApiResponse.error({
    String? message,
    List<String>? errors,
    int? statusCode,
  }) {
    return ApiResponse<T>(
      success: false,
      message: message,
      errors: errors,
      statusCode: statusCode,
    );
  }

  /// Create from JSON response
  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    return ApiResponse<T>(
      success: json['success'] ?? true,
      message: json['message'],
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'],
      meta: json['meta'],
      errors: json['errors'] != null
          ? List<String>.from(json['errors'])
          : null,
      statusCode: json['status_code'],
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data,
      'meta': meta,
      'errors': errors,
      'status_code': statusCode,
    };
  }

  /// Check if the response is successful
  bool get isSuccess => success;

  @override
  String toString() {
    return 'ApiResponse(success: $success, message: $message, data: $data)';
  }
}

/// Paginated API response wrapper for list data with Laravel pagination
class PaginatedApiResponse<T> {
  final bool success;
  final String? message;
  final List<T> data;
  final PaginationMeta meta;
  final List<String>? errors;
  final int? statusCode;

  const PaginatedApiResponse({
    required this.success,
    required this.data,
    required this.meta,
    this.message,
    this.errors,
    this.statusCode,
  });

  /// Create from JSON response
  factory PaginatedApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    final dataList = json['data'] as List<dynamic>? ?? [];
    return PaginatedApiResponse<T>(
      success: json['success'] ?? true,
      message: json['message'],
      data: dataList.map((item) => fromJsonT(item as Map<String, dynamic>)).toList(),
      meta: PaginationMeta.fromJson(json),
      errors: json['errors'] != null
          ? List<String>.from(json['errors'])
          : null,
      statusCode: json['status_code'],
    );
  }

  /// Check if there are more pages
  bool get hasNextPage => meta.hasNextPage;

  /// Check if there are previous pages
  bool get hasPrevPage => meta.hasPrevPage;

  /// Get total number of items
  int get totalItems => meta.total;

  /// Get current page number
  int get currentPage => meta.currentPage;

  /// Get total number of pages
  int get totalPages => meta.totalPages;
}

/// Paginated response wrapper for list data
class PaginatedResponse<T> {
  final List<T> data;
  final PaginationMeta meta;

  const PaginatedResponse({
    required this.data,
    required this.meta,
  });

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    final dataList = json['data'] as List<dynamic>? ?? [];
    return PaginatedResponse<T>(
      data: dataList.map((item) => fromJsonT(item as Map<String, dynamic>)).toList(),
      meta: PaginationMeta.fromJson(json['meta'] ?? {}),
    );
  }

  /// Check if there are more pages
  bool get hasNextPage => meta.hasNextPage;

  /// Check if there are previous pages
  bool get hasPrevPage => meta.hasPrevPage;

  /// Get total number of items
  int get totalItems => meta.total;

  /// Get current page number
  int get currentPage => meta.currentPage;

  /// Get total number of pages
  int get totalPages => meta.totalPages;
}

/// Pagination metadata
class PaginationMeta {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int from;
  final int to;
  final String? path;
  final String? firstPageUrl;
  final String? lastPageUrl;
  final String? nextPageUrl;
  final String? prevPageUrl;

  const PaginationMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.from,
    required this.to,
    this.path,
    this.firstPageUrl,
    this.lastPageUrl,
    this.nextPageUrl,
    this.prevPageUrl,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      currentPage: json['current_page'] ?? 1,
      lastPage: json['last_page'] ?? 1,
      perPage: json['per_page'] ?? 10,
      total: json['total'] ?? 0,
      from: json['from'] ?? 0,
      to: json['to'] ?? 0,
      path: json['path'],
      firstPageUrl: json['first_page_url'],
      lastPageUrl: json['last_page_url'],
      nextPageUrl: json['next_page_url'],
      prevPageUrl: json['prev_page_url'],
    );
  }

  /// Check if there's a next page
  bool get hasNextPage => nextPageUrl != null && currentPage < lastPage;

  /// Check if there's a previous page
  bool get hasPrevPage => prevPageUrl != null && currentPage > 1;

  /// Get total number of pages
  int get totalPages => lastPage;

  Map<String, dynamic> toJson() {
    return {
      'current_page': currentPage,
      'last_page': lastPage,
      'per_page': perPage,
      'total': total,
      'from': from,
      'to': to,
      'path': path,
      'first_page_url': firstPageUrl,
      'last_page_url': lastPageUrl,
      'next_page_url': nextPageUrl,
      'prev_page_url': prevPageUrl,
    };
  }

  @override
  String toString() {
    return 'PaginationMeta(currentPage: $currentPage, totalPages: $totalPages, total: $total)';
  }
}
