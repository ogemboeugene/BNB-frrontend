/// Complaint model for WillingHost BNB Management System
class Complaint {
  final int id;
  final int userId;
  final int? bnbId;
  final String title;
  final String description;
  final ComplaintCategory category;
  final ComplaintPriority priority;
  final ComplaintStatus status;
  final List<String> attachments;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? resolvedAt;
  final String? resolution;
  final int? assignedTo;

  const Complaint({
    required this.id,
    required this.userId,
    this.bnbId,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    this.attachments = const [],
    required this.createdAt,
    required this.updatedAt,
    this.resolvedAt,
    this.resolution,
    this.assignedTo,
  });

  bool get isResolved => status == ComplaintStatus.resolved;
  bool get isClosed => status == ComplaintStatus.closed;
  
  String get formattedId => 'C-${id.toString().padLeft(6, '0')}';

  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      bnbId: json['bnb_id'] as int?,
      title: json['title'] as String,
      description: json['description'] as String,
      category: ComplaintCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => ComplaintCategory.other,
      ),
      priority: ComplaintPriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => ComplaintPriority.medium,
      ),
      status: ComplaintStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ComplaintStatus.open,
      ),
      attachments: List<String>.from(json['attachments'] ?? []),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      resolvedAt: json['resolved_at'] != null 
          ? DateTime.parse(json['resolved_at'] as String)
          : null,
      resolution: json['resolution'] as String?,
      assignedTo: json['assigned_to'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'bnb_id': bnbId,
      'title': title,
      'description': description,
      'category': category.name,
      'priority': priority.name,
      'status': status.name,
      'attachments': attachments,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'resolved_at': resolvedAt?.toIso8601String(),
      'resolution': resolution,
      'assigned_to': assignedTo,
    };
  }
}

/// Complaint stats model
class ComplaintStats {
  final int total;
  final int open;
  final int inProgress;
  final int resolved;
  final int closed;

  ComplaintStats({
    required this.total,
    required this.open,
    required this.inProgress,
    required this.resolved,
    required this.closed,
  });

  factory ComplaintStats.fromJson(Map<String, dynamic> json) {
    return ComplaintStats(
      total: json['total'] ?? 0,
      open: json['open'] ?? 0,
      inProgress: json['in_progress'] ?? 0,
      resolved: json['resolved'] ?? 0,
      closed: json['closed'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'open': open,
      'in_progress': inProgress,
      'resolved': resolved,
      'closed': closed,
    };
  }
}

/// Complaint category enumeration
enum ComplaintCategory {
  booking,
  payment,
  property,
  service,
  technical,
  safety,
  cleanliness,
  communication,
  cancellation,
  refund,
  other,
}

/// Complaint priority enumeration
enum ComplaintPriority {
  low,
  medium,
  high,
  urgent,
}

/// Complaint status enumeration
enum ComplaintStatus {
  open,
  inProgress,
  resolved,
  closed,
}

/// Extension for complaint category display
extension ComplaintCategoryExtension on ComplaintCategory {
  String get displayName {
    switch (this) {
      case ComplaintCategory.booking:
        return 'Booking Issue';
      case ComplaintCategory.payment:
        return 'Payment Issue';
      case ComplaintCategory.property:
        return 'Property Issue';
      case ComplaintCategory.service:
        return 'Service Issue';
      case ComplaintCategory.technical:
        return 'Technical Issue';
      case ComplaintCategory.safety:
        return 'Safety Concern';
      case ComplaintCategory.cleanliness:
        return 'Cleanliness Issue';
      case ComplaintCategory.communication:
        return 'Communication Issue';
      case ComplaintCategory.cancellation:
        return 'Cancellation Issue';
      case ComplaintCategory.refund:
        return 'Refund Request';
      case ComplaintCategory.other:
        return 'Other';
    }
  }
}

/// Extension for complaint priority display
extension ComplaintPriorityExtension on ComplaintPriority {
  String get displayName {
    switch (this) {
      case ComplaintPriority.low:
        return 'Low';
      case ComplaintPriority.medium:
        return 'Medium';
      case ComplaintPriority.high:
        return 'High';
      case ComplaintPriority.urgent:
        return 'Urgent';
    }
  }
}

/// Extension for complaint status display
extension ComplaintStatusExtension on ComplaintStatus {
  String get displayName {
    switch (this) {
      case ComplaintStatus.open:
        return 'Open';
      case ComplaintStatus.inProgress:
        return 'In Progress';
      case ComplaintStatus.resolved:
        return 'Resolved';
      case ComplaintStatus.closed:
        return 'Closed';
    }
  }
}
