import 'package:json_annotation/json_annotation.dart';

part 'user_preferences.g.dart';

/// User preferences model
@JsonSerializable()
class UserPreferences {
  final int id;
  
  @JsonKey(name: 'user_id')
  final int userId;
  
  // Notification preferences
  @JsonKey(name: 'email_notifications')
  final bool emailNotifications;
  
  @JsonKey(name: 'push_notifications')
  final bool pushNotifications;
  
  @JsonKey(name: 'sms_notifications')
  final bool smsNotifications;
  
  @JsonKey(name: 'booking_notifications')
  final bool bookingNotifications;
  
  @JsonKey(name: 'review_notifications')
  final bool reviewNotifications;
  
  @JsonKey(name: 'marketing_notifications')
  final bool marketingNotifications;
  
  // App preferences
  @JsonKey(name: 'theme_mode')
  final String themeMode; // 'light', 'dark', 'system'
  
  @JsonKey(name: 'language_code')
  final String languageCode;
  
  @JsonKey(name: 'currency_code')
  final String currencyCode;
  
  @JsonKey(name: 'timezone')
  final String timezone;
  
  // Privacy preferences
  @JsonKey(name: 'profile_visibility')
  final String profileVisibility; // 'public', 'private', 'friends'
  
  @JsonKey(name: 'data_sharing')
  final bool dataSharing;
  
  @JsonKey(name: 'analytics_tracking')
  final bool analyticsTracking;
  
  // Communication preferences
  @JsonKey(name: 'preferred_contact_method')
  final String preferredContactMethod; // 'email', 'phone', 'sms'
  
  @JsonKey(name: 'auto_reply_enabled')
  final bool autoReplyEnabled;
  
  @JsonKey(name: 'auto_reply_message')
  final String? autoReplyMessage;
  
  // Display preferences
  @JsonKey(name: 'date_format')
  final String dateFormat; // 'MM/dd/yyyy', 'dd/MM/yyyy', 'yyyy-MM-dd'
  
  @JsonKey(name: 'time_format')
  final String timeFormat; // '12h', '24h'
  
  @JsonKey(name: 'distance_unit')
  final String distanceUnit; // 'km', 'miles'
  
  @JsonKey(name: 'items_per_page')
  final int itemsPerPage;
  
  // Security preferences
  @JsonKey(name: 'two_factor_enabled')
  final bool twoFactorEnabled;
  
  @JsonKey(name: 'login_alerts')
  final bool loginAlerts;
  
  @JsonKey(name: 'session_timeout')
  final int sessionTimeout; // in minutes
  
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  const UserPreferences({
    required this.id,
    required this.userId,
    this.emailNotifications = true,
    this.pushNotifications = true,
    this.smsNotifications = false,
    this.bookingNotifications = true,
    this.reviewNotifications = true,
    this.marketingNotifications = false,
    this.themeMode = 'system',
    this.languageCode = 'en',
    this.currencyCode = 'USD',
    this.timezone = 'UTC',
    this.profileVisibility = 'public',
    this.dataSharing = false,
    this.analyticsTracking = true,
    this.preferredContactMethod = 'email',
    this.autoReplyEnabled = false,
    this.autoReplyMessage,
    this.dateFormat = 'MM/dd/yyyy',
    this.timeFormat = '12h',
    this.distanceUnit = 'km',
    this.itemsPerPage = 10,
    this.twoFactorEnabled = false,
    this.loginAlerts = true,
    this.sessionTimeout = 30,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesFromJson(json);

  Map<String, dynamic> toJson() => _$UserPreferencesToJson(this);

  UserPreferences copyWith({
    int? id,
    int? userId,
    bool? emailNotifications,
    bool? pushNotifications,
    bool? smsNotifications,
    bool? bookingNotifications,
    bool? reviewNotifications,
    bool? marketingNotifications,
    String? themeMode,
    String? languageCode,
    String? currencyCode,
    String? timezone,
    String? profileVisibility,
    bool? dataSharing,
    bool? analyticsTracking,
    String? preferredContactMethod,
    bool? autoReplyEnabled,
    String? autoReplyMessage,
    String? dateFormat,
    String? timeFormat,
    String? distanceUnit,
    int? itemsPerPage,
    bool? twoFactorEnabled,
    bool? loginAlerts,
    int? sessionTimeout,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserPreferences(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      emailNotifications: emailNotifications ?? this.emailNotifications,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      smsNotifications: smsNotifications ?? this.smsNotifications,
      bookingNotifications: bookingNotifications ?? this.bookingNotifications,
      reviewNotifications: reviewNotifications ?? this.reviewNotifications,
      marketingNotifications: marketingNotifications ?? this.marketingNotifications,
      themeMode: themeMode ?? this.themeMode,
      languageCode: languageCode ?? this.languageCode,
      currencyCode: currencyCode ?? this.currencyCode,
      timezone: timezone ?? this.timezone,
      profileVisibility: profileVisibility ?? this.profileVisibility,
      dataSharing: dataSharing ?? this.dataSharing,
      analyticsTracking: analyticsTracking ?? this.analyticsTracking,
      preferredContactMethod: preferredContactMethod ?? this.preferredContactMethod,
      autoReplyEnabled: autoReplyEnabled ?? this.autoReplyEnabled,
      autoReplyMessage: autoReplyMessage ?? this.autoReplyMessage,
      dateFormat: dateFormat ?? this.dateFormat,
      timeFormat: timeFormat ?? this.timeFormat,
      distanceUnit: distanceUnit ?? this.distanceUnit,
      itemsPerPage: itemsPerPage ?? this.itemsPerPage,
      twoFactorEnabled: twoFactorEnabled ?? this.twoFactorEnabled,
      loginAlerts: loginAlerts ?? this.loginAlerts,
      sessionTimeout: sessionTimeout ?? this.sessionTimeout,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// User preferences update request
@JsonSerializable()
class UserPreferencesUpdateRequest {
  // Notification preferences
  @JsonKey(name: 'email_notifications')
  final bool? emailNotifications;
  
  @JsonKey(name: 'push_notifications')
  final bool? pushNotifications;
  
  @JsonKey(name: 'sms_notifications')
  final bool? smsNotifications;
  
  @JsonKey(name: 'booking_notifications')
  final bool? bookingNotifications;
  
  @JsonKey(name: 'review_notifications')
  final bool? reviewNotifications;
  
  @JsonKey(name: 'marketing_notifications')
  final bool? marketingNotifications;
  
  // App preferences
  @JsonKey(name: 'theme_mode')
  final String? themeMode;
  
  @JsonKey(name: 'language_code')
  final String? languageCode;
  
  @JsonKey(name: 'currency_code')
  final String? currencyCode;
  
  @JsonKey(name: 'timezone')
  final String? timezone;
  
  // Privacy preferences
  @JsonKey(name: 'profile_visibility')
  final String? profileVisibility;
  
  @JsonKey(name: 'data_sharing')
  final bool? dataSharing;
  
  @JsonKey(name: 'analytics_tracking')
  final bool? analyticsTracking;
  
  // Communication preferences
  @JsonKey(name: 'preferred_contact_method')
  final String? preferredContactMethod;
  
  @JsonKey(name: 'auto_reply_enabled')
  final bool? autoReplyEnabled;
  
  @JsonKey(name: 'auto_reply_message')
  final String? autoReplyMessage;
  
  // Display preferences
  @JsonKey(name: 'date_format')
  final String? dateFormat;
  
  @JsonKey(name: 'time_format')
  final String? timeFormat;
  
  @JsonKey(name: 'distance_unit')
  final String? distanceUnit;
  
  @JsonKey(name: 'items_per_page')
  final int? itemsPerPage;
  
  // Security preferences
  @JsonKey(name: 'two_factor_enabled')
  final bool? twoFactorEnabled;
  
  @JsonKey(name: 'login_alerts')
  final bool? loginAlerts;
  
  @JsonKey(name: 'session_timeout')
  final int? sessionTimeout;

  const UserPreferencesUpdateRequest({
    this.emailNotifications,
    this.pushNotifications,
    this.smsNotifications,
    this.bookingNotifications,
    this.reviewNotifications,
    this.marketingNotifications,
    this.themeMode,
    this.languageCode,
    this.currencyCode,
    this.timezone,
    this.profileVisibility,
    this.dataSharing,
    this.analyticsTracking,
    this.preferredContactMethod,
    this.autoReplyEnabled,
    this.autoReplyMessage,
    this.dateFormat,
    this.timeFormat,
    this.distanceUnit,
    this.itemsPerPage,
    this.twoFactorEnabled,
    this.loginAlerts,
    this.sessionTimeout,
  });

  factory UserPreferencesUpdateRequest.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesUpdateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$UserPreferencesUpdateRequestToJson(this);
}

/// Predefined theme modes
enum ThemeMode {
  light,
  dark,
  system;

  String get displayName {
    switch (this) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System Default';
    }
  }

  String get apiValue => name;
}

/// Predefined profile visibility options
enum ProfileVisibility {
  public,
  private,
  friends;

  String get displayName {
    switch (this) {
      case ProfileVisibility.public:
        return 'Public';
      case ProfileVisibility.private:
        return 'Private';
      case ProfileVisibility.friends:
        return 'Friends Only';
    }
  }

  String get apiValue => name;
}

/// Predefined contact methods
enum ContactMethod {
  email,
  phone,
  sms;

  String get displayName {
    switch (this) {
      case ContactMethod.email:
        return 'Email';
      case ContactMethod.phone:
        return 'Phone';
      case ContactMethod.sms:
        return 'SMS';
    }
  }

  String get apiValue => name;
}

/// Predefined date formats
enum DateFormat {
  mmDdYyyy('MM/dd/yyyy'),
  ddMmYyyy('dd/MM/yyyy'),
  yyyyMmDd('yyyy-MM-dd');

  const DateFormat(this.format);
  final String format;

  String get displayName {
    switch (this) {
      case DateFormat.mmDdYyyy:
        return 'MM/DD/YYYY';
      case DateFormat.ddMmYyyy:
        return 'DD/MM/YYYY';
      case DateFormat.yyyyMmDd:
        return 'YYYY-MM-DD';
    }
  }

  String get apiValue => format;
}

/// Predefined time formats
enum TimeFormat {
  twelve('12h'),
  twentyFour('24h');

  const TimeFormat(this.format);
  final String format;

  String get displayName {
    switch (this) {
      case TimeFormat.twelve:
        return '12 Hour';
      case TimeFormat.twentyFour:
        return '24 Hour';
    }
  }

  String get apiValue => format;
}

/// Predefined distance units
enum DistanceUnit {
  kilometers('km'),
  miles('miles');

  const DistanceUnit(this.unit);
  final String unit;

  String get displayName {
    switch (this) {
      case DistanceUnit.kilometers:
        return 'Kilometers';
      case DistanceUnit.miles:
        return 'Miles';
    }
  }

  String get apiValue => unit;
}