/// Notification model for WillingHost BNB Management System
class AppNotification {
  final int id;
  final int userId;
  final String title;
  final String body;
  final NotificationType type;
  final Map<String, dynamic>? data;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.data,
    this.isRead = false,
    required this.createdAt,
    this.readAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      title: json['title'] as String,
      body: json['body'] as String,
      type: NotificationType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => NotificationType.general,
      ),
      data: json['data'] as Map<String, dynamic>?,
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      readAt: json['read_at'] != null 
          ? DateTime.parse(json['read_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'body': body,
      'type': type.name,
      'data': data,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
      'read_at': readAt?.toIso8601String(),
    };
  }

  AppNotification copyWith({
    int? id,
    int? userId,
    String? title,
    String? body,
    NotificationType? type,
    Map<String, dynamic>? data,
    bool? isRead,
    DateTime? createdAt,
    DateTime? readAt,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      data: data ?? this.data,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
    );
  }
}

/// Notification count model
class NotificationCount {
  final int total;
  final int unread;
  final int read;

  NotificationCount({
    required this.total,
    required this.unread,
    required this.read,
  });

  factory NotificationCount.fromJson(Map<String, dynamic> json) {
    return NotificationCount(
      total: json['total'] ?? 0,
      unread: json['unread'] ?? 0,
      read: json['read'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'unread': unread,
      'read': read,
    };
  }
}

/// Notification preferences model
class NotificationPreferences {
  final bool emailNotifications;
  final bool pushNotifications;
  final bool smsNotifications;
  final bool bookingUpdates;
  final bool paymentReminders;
  final bool maintenanceAlerts;
  final bool complaintUpdates;

  NotificationPreferences({
    required this.emailNotifications,
    required this.pushNotifications,
    required this.smsNotifications,
    required this.bookingUpdates,
    required this.paymentReminders,
    required this.maintenanceAlerts,
    required this.complaintUpdates,
  });

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      emailNotifications: json['email_notifications'] ?? true,
      pushNotifications: json['push_notifications'] ?? true,
      smsNotifications: json['sms_notifications'] ?? false,
      bookingUpdates: json['booking_updates'] ?? true,
      paymentReminders: json['payment_reminders'] ?? true,
      maintenanceAlerts: json['maintenance_alerts'] ?? true,
      complaintUpdates: json['complaint_updates'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email_notifications': emailNotifications,
      'push_notifications': pushNotifications,
      'sms_notifications': smsNotifications,
      'booking_updates': bookingUpdates,
      'payment_reminders': paymentReminders,
      'maintenance_alerts': maintenanceAlerts,
      'complaint_updates': complaintUpdates,
    };
  }

  NotificationPreferences copyWith({
    bool? emailNotifications,
    bool? pushNotifications,
    bool? smsNotifications,
    bool? bookingUpdates,
    bool? paymentReminders,
    bool? maintenanceAlerts,
    bool? complaintUpdates,
  }) {
    return NotificationPreferences(
      emailNotifications: emailNotifications ?? this.emailNotifications,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      smsNotifications: smsNotifications ?? this.smsNotifications,
      bookingUpdates: bookingUpdates ?? this.bookingUpdates,
      paymentReminders: paymentReminders ?? this.paymentReminders,
      maintenanceAlerts: maintenanceAlerts ?? this.maintenanceAlerts,
      complaintUpdates: complaintUpdates ?? this.complaintUpdates,
    );
  }
}

/// Notification type enumeration
enum NotificationType {
  booking,
  payment,
  bnb,
  complaint,
  system,
  marketing,
  general,
}

/// Extension for notification type display
extension NotificationTypeExtension on NotificationType {
  String get displayName {
    switch (this) {
      case NotificationType.booking:
        return 'Booking';
      case NotificationType.payment:
        return 'Payment';
      case NotificationType.bnb:
        return 'Property';
      case NotificationType.complaint:
        return 'Support';
      case NotificationType.system:
        return 'System';
      case NotificationType.marketing:
        return 'Marketing';
      case NotificationType.general:
        return 'General';
    }
  }

  String get iconPath {
    switch (this) {
      case NotificationType.booking:
        return 'calendar_month';
      case NotificationType.payment:
        return 'payment';
      case NotificationType.bnb:
        return 'home';
      case NotificationType.complaint:
        return 'support_agent';
      case NotificationType.system:
        return 'settings';
      case NotificationType.marketing:
        return 'campaign';
      case NotificationType.general:
        return 'notifications';
    }
  }
}
