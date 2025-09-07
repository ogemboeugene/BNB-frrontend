/// Bill model for WillingHost BNB Management System
class Bill {
  final int id;
  final int userId;
  final int? bnbId;
  final String title;
  final String description;
  final double amount;
  final BillStatus status;
  final BillType type;
  final DateTime dueDate;
  final DateTime? paidAt;
  final String? paymentMethod;
  final String? transactionId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Bill({
    required this.id,
    required this.userId,
    this.bnbId,
    required this.title,
    required this.description,
    required this.amount,
    required this.status,
    required this.type,
    required this.dueDate,
    this.paidAt,
    this.paymentMethod,
    this.transactionId,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isPaid => status == BillStatus.paid;
  bool get isOverdue => status != BillStatus.paid && DateTime.now().isAfter(dueDate);
  
  String get formattedAmount => '\$${amount.toStringAsFixed(2)}';

  factory Bill.fromJson(Map<String, dynamic> json) {
    return Bill(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      bnbId: json['bnb_id'] as int?,
      title: json['title'] as String,
      description: json['description'] as String,
      amount: (json['amount'] as num).toDouble(),
      status: BillStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => BillStatus.pending,
      ),
      type: BillType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => BillType.other,
      ),
      dueDate: DateTime.parse(json['due_date'] as String),
      paidAt: json['paid_at'] != null 
          ? DateTime.parse(json['paid_at'] as String)
          : null,
      paymentMethod: json['payment_method'] as String?,
      transactionId: json['transaction_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'bnb_id': bnbId,
      'title': title,
      'description': description,
      'amount': amount,
      'status': status.name,
      'type': type.name,
      'due_date': dueDate.toIso8601String(),
      'paid_at': paidAt?.toIso8601String(),
      'payment_method': paymentMethod,
      'transaction_id': transactionId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

/// Bill status enumeration
enum BillStatus {
  pending,
  paid,
  overdue,
  cancelled,
}

/// Bill type enumeration
enum BillType {
  subscription,
  commission,
  maintenance,
  cleaning,
  utilities,
  insurance,
  tax,
  other,
}

/// Extension for bill status display
extension BillStatusExtension on BillStatus {
  String get displayName {
    switch (this) {
      case BillStatus.pending:
        return 'Pending';
      case BillStatus.paid:
        return 'Paid';
      case BillStatus.overdue:
        return 'Overdue';
      case BillStatus.cancelled:
        return 'Cancelled';
    }
  }
}

/// Extension for bill type display
extension BillTypeExtension on BillType {
  String get displayName {
    switch (this) {
      case BillType.subscription:
        return 'Subscription';
      case BillType.commission:
        return 'Commission';
      case BillType.maintenance:
        return 'Maintenance';
      case BillType.cleaning:
        return 'Cleaning';
      case BillType.utilities:
        return 'Utilities';
      case BillType.insurance:
        return 'Insurance';
      case BillType.tax:
        return 'Tax';
      case BillType.other:
        return 'Other';
    }
  }
}
