// lib/models/pagination.dart
import 'bnb.dart';

class PaginationMeta {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  PaginationMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      currentPage: json['current_page'],
      lastPage: json['last_page'],
      perPage: json['per_page'],
      total: json['total'],
    );
  }

  bool get hasNextPage => currentPage < lastPage;
  bool get hasPreviousPage => currentPage > 1;
  int get nextPage => hasNextPage ? currentPage + 1 : currentPage;
  int get previousPage => hasPreviousPage ? currentPage - 1 : currentPage;
}

class PaginatedBNBResponse {
  final List<BNB> data;
  final PaginationMeta meta;

  PaginatedBNBResponse({
    required this.data,
    required this.meta,
  });

  factory PaginatedBNBResponse.fromJson(Map<String, dynamic> json) {
    return PaginatedBNBResponse(
      data: (json['data'] as List).map((item) => BNB.fromJson(item)).toList(),
      meta: PaginationMeta.fromJson(json['meta']),
    );
  }
}
