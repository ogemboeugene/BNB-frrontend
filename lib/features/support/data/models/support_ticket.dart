import 'package:json_annotation/json_annotation.dart';

part 'support_ticket.g.dart';

/// Support ticket model for customer support system
@JsonSerializable()
class SupportTicket {
  final int? id;
  
  @JsonKey(name: 'ticket_number')
  final String ticketNumber;
  
  final String subject;
  final String message;
  final TicketStatus status;
  final TicketPriority priority;
  final TicketCategory category;
  
  final List<String>? attachments;
  
  @JsonKey(name: 'resolved_at')
  final DateTime? resolvedAt;
  
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
  
  final TicketUser? user;

  const SupportTicket({
    this.id,
    required this.ticketNumber,
    required this.subject,
    required this.message,
    this.status = TicketStatus.open,
    this.priority = TicketPriority.medium,
    this.category = TicketCategory.general,
    this.attachments,
    this.resolvedAt,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) => _$SupportTicketFromJson(json);
  Map<String, dynamic> toJson() => _$SupportTicketToJson(this);

  /// Create a copy of this ticket with updated fields
  SupportTicket copyWith({
    int? id,
    String? ticketNumber,
    String? subject,
    String? message,
    TicketStatus? status,
    TicketPriority? priority,
    TicketCategory? category,
    List<String>? attachments,
    DateTime? resolvedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    TicketUser? user,
  }) {
    return SupportTicket(
      id: id ?? this.id,
      ticketNumber: ticketNumber ?? this.ticketNumber,
      subject: subject ?? this.subject,
      message: message ?? this.message,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      attachments: attachments ?? this.attachments,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      user: user ?? this.user,
    );
  }

  /// Check if ticket is active (open or in progress)
  bool get isActive => status == TicketStatus.open || status == TicketStatus.inProgress;

  /// Check if ticket is resolved
  bool get isResolved => status == TicketStatus.resolved || status == TicketStatus.closed;

  /// Get status color
  String get statusColor {
    switch (status) {
      case TicketStatus.open:
        return '#FF6B6B'; // Red
      case TicketStatus.inProgress:
        return '#4ECDC4'; // Teal
      case TicketStatus.resolved:
        return '#45B7D1'; // Blue
      case TicketStatus.closed:
        return '#96CEB4'; // Green
    }
  }

  /// Get priority color
  String get priorityColor {
    switch (priority) {
      case TicketPriority.low:
        return '#96CEB4'; // Green
      case TicketPriority.medium:
        return '#FFEAA7'; // Yellow
      case TicketPriority.high:
        return '#FDCB6E'; // Orange
      case TicketPriority.urgent:
        return '#E17055'; // Red
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SupportTicket && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// User information for support tickets
@JsonSerializable()
class TicketUser {
  final int id;
  final String name;
  final String? email;
  final String? avatar;

  const TicketUser({
    required this.id,
    required this.name,
    this.email,
    this.avatar,
  });

  factory TicketUser.fromJson(Map<String, dynamic> json) => _$TicketUserFromJson(json);
  Map<String, dynamic> toJson() => _$TicketUserToJson(this);
}

/// Support ticket creation request
@JsonSerializable()
class SupportTicketRequest {
  final String subject;
  final String message;
  final TicketPriority priority;
  final TicketCategory category;
  final List<String>? attachments;

  const SupportTicketRequest({
    required this.subject,
    required this.message,
    this.priority = TicketPriority.medium,
    this.category = TicketCategory.general,
    this.attachments,
  });

  factory SupportTicketRequest.fromJson(Map<String, dynamic> json) => _$SupportTicketRequestFromJson(json);
  Map<String, dynamic> toJson() => _$SupportTicketRequestToJson(this);

  /// Validate the request
  List<String> validate() {
    final errors = <String>[];
    
    if (subject.trim().isEmpty) {
      errors.add('Subject is required');
    } else if (subject.length > 255) {
      errors.add('Subject must not exceed 255 characters');
    }
    
    if (message.trim().isEmpty) {
      errors.add('Message is required');
    } else if (message.length > 2000) {
      errors.add('Message must not exceed 2000 characters');
    }
    
    if (attachments != null && attachments!.length > 5) {
      errors.add('Maximum 5 attachments allowed');
    }
    
    return errors;
  }
}

/// Support ticket update request
@JsonSerializable()
class SupportTicketUpdateRequest {
  final String? message;
  final TicketPriority? priority;
  final TicketStatus? status;

  const SupportTicketUpdateRequest({
    this.message,
    this.priority,
    this.status,
  });

  factory SupportTicketUpdateRequest.fromJson(Map<String, dynamic> json) => _$SupportTicketUpdateRequestFromJson(json);
  Map<String, dynamic> toJson() => _$SupportTicketUpdateRequestToJson(this);
}

/// Support ticket list response with pagination
@JsonSerializable()
class SupportTicketListResponse {
  final List<SupportTicket> data;
  final TicketMeta meta;

  const SupportTicketListResponse({
    required this.data,
    required this.meta,
  });

  factory SupportTicketListResponse.fromJson(Map<String, dynamic> json) => _$SupportTicketListResponseFromJson(json);
  Map<String, dynamic> toJson() => _$SupportTicketListResponseToJson(this);
}

/// Support ticket metadata with pagination
@JsonSerializable()
class TicketMeta {
  @JsonKey(name: 'current_page')
  final int currentPage;
  
  @JsonKey(name: 'last_page')
  final int lastPage;
  
  @JsonKey(name: 'per_page')
  final int perPage;
  
  final int total;

  const TicketMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory TicketMeta.fromJson(Map<String, dynamic> json) => _$TicketMetaFromJson(json);
  Map<String, dynamic> toJson() => _$TicketMetaToJson(this);
}

/// Ticket status enumeration
enum TicketStatus {
  @JsonValue('open')
  open,
  
  @JsonValue('in_progress')
  inProgress,
  
  @JsonValue('resolved')
  resolved,
  
  @JsonValue('closed')
  closed;

  /// Display name for the status
  String get displayName {
    switch (this) {
      case TicketStatus.open:
        return 'Open';
      case TicketStatus.inProgress:
        return 'In Progress';
      case TicketStatus.resolved:
        return 'Resolved';
      case TicketStatus.closed:
        return 'Closed';
    }
  }

  /// Get status from string
  static TicketStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'open':
        return TicketStatus.open;
      case 'in_progress':
        return TicketStatus.inProgress;
      case 'resolved':
        return TicketStatus.resolved;
      case 'closed':
        return TicketStatus.closed;
      default:
        return TicketStatus.open;
    }
  }
}

/// Ticket priority enumeration
enum TicketPriority {
  @JsonValue('low')
  low,
  
  @JsonValue('medium')
  medium,
  
  @JsonValue('high')
  high,
  
  @JsonValue('urgent')
  urgent;

  /// Display name for the priority
  String get displayName {
    switch (this) {
      case TicketPriority.low:
        return 'Low';
      case TicketPriority.medium:
        return 'Medium';
      case TicketPriority.high:
        return 'High';
      case TicketPriority.urgent:
        return 'Urgent';
    }
  }

  /// Get priority from string
  static TicketPriority fromString(String priority) {
    switch (priority.toLowerCase()) {
      case 'low':
        return TicketPriority.low;
      case 'medium':
        return TicketPriority.medium;
      case 'high':
        return TicketPriority.high;
      case 'urgent':
        return TicketPriority.urgent;
      default:
        return TicketPriority.medium;
    }
  }
}

/// Ticket category enumeration
enum TicketCategory {
  @JsonValue('technical')
  technical,
  
  @JsonValue('billing')
  billing,
  
  @JsonValue('general')
  general,
  
  @JsonValue('booking')
  booking,
  
  @JsonValue('account')
  account;

  /// Display name for the category
  String get displayName {
    switch (this) {
      case TicketCategory.technical:
        return 'Technical';
      case TicketCategory.billing:
        return 'Billing';
      case TicketCategory.general:
        return 'General';
      case TicketCategory.booking:
        return 'Booking';
      case TicketCategory.account:
        return 'Account';
    }
  }

  /// Get category from string
  static TicketCategory fromString(String category) {
    switch (category.toLowerCase()) {
      case 'technical':
        return TicketCategory.technical;
      case 'billing':
        return TicketCategory.billing;
      case 'general':
        return TicketCategory.general;
      case 'booking':
        return TicketCategory.booking;
      case 'account':
        return TicketCategory.account;
      default:
        return TicketCategory.general;
    }
  }

  /// Get category icon
  String get icon {
    switch (this) {
      case TicketCategory.technical:
        return '🔧';
      case TicketCategory.billing:
        return '💳';
      case TicketCategory.general:
        return '💬';
      case TicketCategory.booking:
        return '📅';
      case TicketCategory.account:
        return '👤';
    }
  }
}