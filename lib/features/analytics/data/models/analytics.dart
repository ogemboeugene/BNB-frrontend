import 'package:json_annotation/json_annotation.dart';

part 'analytics.g.dart';

/// User dashboard analytics data model
@JsonSerializable()
class DashboardAnalytics {
  @JsonKey(name: 'total_properties')
  final int totalProperties;
  
  @JsonKey(name: 'total_views')
  final int totalViews;
  
  @JsonKey(name: 'total_bookings')
  final int totalBookings;
  
  @JsonKey(name: 'total_revenue')
  final double totalRevenue;
  
  @JsonKey(name: 'average_rating')
  final double averageRating;

  const DashboardAnalytics({
    required this.totalProperties,
    required this.totalViews,
    required this.totalBookings,
    required this.totalRevenue,
    required this.averageRating,
  });

  factory DashboardAnalytics.fromJson(Map<String, dynamic> json) =>
      _$DashboardAnalyticsFromJson(json);

  Map<String, dynamic> toJson() => _$DashboardAnalyticsToJson(this);

  DashboardAnalytics copyWith({
    int? totalProperties,
    int? totalViews,
    int? totalBookings,
    double? totalRevenue,
    double? averageRating,
  }) {
    return DashboardAnalytics(
      totalProperties: totalProperties ?? this.totalProperties,
      totalViews: totalViews ?? this.totalViews,
      totalBookings: totalBookings ?? this.totalBookings,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      averageRating: averageRating ?? this.averageRating,
    );
  }
}

/// Property-specific analytics data model
@JsonSerializable()
class PropertyAnalytics {
  @JsonKey(name: 'property_id')
  final int propertyId;
  
  @JsonKey(name: 'total_views')
  final int totalViews;
  
  @JsonKey(name: 'total_bookings')
  final int totalBookings;
  
  @JsonKey(name: 'revenue')
  final double revenue;
  
  @JsonKey(name: 'average_rating')
  final double averageRating;
  
  @JsonKey(name: 'views_this_month')
  final int viewsThisMonth;

  const PropertyAnalytics({
    required this.propertyId,
    required this.totalViews,
    required this.totalBookings,
    required this.revenue,
    required this.averageRating,
    required this.viewsThisMonth,
  });

  factory PropertyAnalytics.fromJson(Map<String, dynamic> json) =>
      _$PropertyAnalyticsFromJson(json);

  Map<String, dynamic> toJson() => _$PropertyAnalyticsToJson(this);

  PropertyAnalytics copyWith({
    int? propertyId,
    int? totalViews,
    int? totalBookings,
    double? revenue,
    double? averageRating,
    int? viewsThisMonth,
  }) {
    return PropertyAnalytics(
      propertyId: propertyId ?? this.propertyId,
      totalViews: totalViews ?? this.totalViews,
      totalBookings: totalBookings ?? this.totalBookings,
      revenue: revenue ?? this.revenue,
      averageRating: averageRating ?? this.averageRating,
      viewsThisMonth: viewsThisMonth ?? this.viewsThisMonth,
    );
  }
}

/// Analytics period filter enum
enum AnalyticsPeriod {
  week,
  month,
  quarter,
  year;

  String get displayName {
    switch (this) {
      case AnalyticsPeriod.week:
        return 'This Week';
      case AnalyticsPeriod.month:
        return 'This Month';
      case AnalyticsPeriod.quarter:
        return 'This Quarter';
      case AnalyticsPeriod.year:
        return 'This Year';
    }
  }

  String get apiValue {
    switch (this) {
      case AnalyticsPeriod.week:
        return 'week';
      case AnalyticsPeriod.month:
        return 'month';
      case AnalyticsPeriod.quarter:
        return 'quarter';
      case AnalyticsPeriod.year:
        return 'year';
    }
  }
}

/// Analytics metric type enum
enum AnalyticsMetric {
  views,
  bookings,
  revenue,
  rating;

  String get displayName {
    switch (this) {
      case AnalyticsMetric.views:
        return 'Views';
      case AnalyticsMetric.bookings:
        return 'Bookings';
      case AnalyticsMetric.revenue:
        return 'Revenue';
      case AnalyticsMetric.rating:
        return 'Rating';
    }
  }
}