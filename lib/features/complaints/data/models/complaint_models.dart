/// Enum for complaint status
enum ComplaintStatus {
  pending,
  open,
  inProgress,
  resolved,
  rejected,
  cancelled;

  String get displayName {
    switch (this) {
      case ComplaintStatus.pending:
        return 'Pending';
      case ComplaintStatus.open:
        return 'Open';
      case ComplaintStatus.inProgress:
        return 'In Progress';
      case ComplaintStatus.resolved:
        return 'Resolved';
      case ComplaintStatus.rejected:
        return 'Rejected';
      case ComplaintStatus.cancelled:
        return 'Cancelled';
    }
  }
}

/// Enum for complaint category
enum ComplaintCategory {
  property,
  service,
  billing,
  safety,
  cleanliness,
  noise,
  maintenance,
  communication,
  other;

  String get displayName {
    switch (this) {
      case ComplaintCategory.property:
        return 'Property';
      case ComplaintCategory.service:
        return 'Service';
      case ComplaintCategory.billing:
        return 'Billing';
      case ComplaintCategory.safety:
        return 'Safety';
      case ComplaintCategory.cleanliness:
        return 'Cleanliness';
      case ComplaintCategory.noise:
        return 'Noise';
      case ComplaintCategory.maintenance:
        return 'Maintenance';
      case ComplaintCategory.communication:
        return 'Communication';
      case ComplaintCategory.other:
        return 'Other';
    }
  }
}

/// Enum for complaint priority
enum ComplaintPriority {
  low,
  medium,
  high,
  urgent;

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

/// Model for complaint statistics
class ComplaintStats {
  final int total;
  final int pending;
  final int open;
  final int inProgress;
  final int resolved;
  final int rejected;
  final Map<ComplaintCategory, int> byCategory;
  final Map<ComplaintPriority, int> byPriority;

  const ComplaintStats({
    required this.total,
    required this.pending,
    required this.open,
    required this.inProgress,
    required this.resolved,
    required this.rejected,
    required this.byCategory,
    required this.byPriority,
  });

  // Getter properties for backward compatibility
  int get totalComplaints => total;
  int get openComplaints => open;
  int get inProgressComplaints => inProgress;
  int get resolvedComplaints => resolved;
  double get averageResolutionTime => 2.5; // Mock data in days

  factory ComplaintStats.fromJson(Map<String, dynamic> json) {
    return ComplaintStats(
      total: json['total'] ?? 0,
      pending: json['pending'] ?? 0,
      open: json['open'] ?? 0,
      inProgress: json['in_progress'] ?? 0,
      resolved: json['resolved'] ?? 0,
      rejected: json['rejected'] ?? 0,
      byCategory: Map<ComplaintCategory, int>.from(
        json['by_category']?.map(
          (key, value) => MapEntry(
            ComplaintCategory.values.firstWhere(
              (e) => e.name == key,
              orElse: () => ComplaintCategory.other,
            ),
            value as int,
          ),
        ) ?? {},
      ),
      byPriority: Map<ComplaintPriority, int>.from(
        json['by_priority']?.map(
          (key, value) => MapEntry(
            ComplaintPriority.values.firstWhere(
              (e) => e.name == key,
              orElse: () => ComplaintPriority.low,
            ),
            value as int,
          ),
        ) ?? {},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'pending': pending,
      'open': open,
      'in_progress': inProgress,
      'resolved': resolved,
      'rejected': rejected,
      'by_category': byCategory.map(
        (key, value) => MapEntry(key.name, value),
      ),
      'by_priority': byPriority.map(
        (key, value) => MapEntry(key.name, value),
      ),
    };
  }
}

/// Base complaint model
class Complaint {
  final int id;
  final String title;
  final String description;
  final ComplaintStatus status;
  final ComplaintCategory category;
  final ComplaintPriority priority;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? resolvedAt;
  final String? response;
  final List<String> attachments;

  const Complaint({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.category,
    required this.priority,
    required this.createdAt,
    this.updatedAt,
    this.resolvedAt,
    this.response,
    this.attachments = const [],
  });

  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: ComplaintStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ComplaintStatus.pending,
      ),
      category: ComplaintCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => ComplaintCategory.other,
      ),
      priority: ComplaintPriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => ComplaintPriority.low,
      ),
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      resolvedAt: json['resolved_at'] != null ? DateTime.parse(json['resolved_at']) : null,
      response: json['response'],
      attachments: List<String>.from(json['attachments'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status.name,
      'category': category.name,
      'priority': priority.name,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'resolved_at': resolvedAt?.toIso8601String(),
      'response': response,
      'attachments': attachments,
    };
  }

  String get formattedId => 'C${id.toString().padLeft(6, '0')}';

  bool get isResolved => status == ComplaintStatus.resolved;
}
