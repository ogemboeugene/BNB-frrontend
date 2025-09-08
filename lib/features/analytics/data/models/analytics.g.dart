// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DashboardAnalytics _$DashboardAnalyticsFromJson(Map<String, dynamic> json) =>
    DashboardAnalytics(
      totalProperties: (json['total_properties'] as num).toInt(),
      totalViews: (json['total_views'] as num).toInt(),
      totalBookings: (json['total_bookings'] as num).toInt(),
      totalRevenue: (json['total_revenue'] as num).toDouble(),
      averageRating: (json['average_rating'] as num).toDouble(),
    );

Map<String, dynamic> _$DashboardAnalyticsToJson(DashboardAnalytics instance) =>
    <String, dynamic>{
      'total_properties': instance.totalProperties,
      'total_views': instance.totalViews,
      'total_bookings': instance.totalBookings,
      'total_revenue': instance.totalRevenue,
      'average_rating': instance.averageRating,
    };

PropertyAnalytics _$PropertyAnalyticsFromJson(Map<String, dynamic> json) =>
    PropertyAnalytics(
      propertyId: (json['property_id'] as num).toInt(),
      totalViews: (json['total_views'] as num).toInt(),
      totalBookings: (json['total_bookings'] as num).toInt(),
      revenue: (json['revenue'] as num).toDouble(),
      averageRating: (json['average_rating'] as num).toDouble(),
      viewsThisMonth: (json['views_this_month'] as num).toInt(),
    );

Map<String, dynamic> _$PropertyAnalyticsToJson(PropertyAnalytics instance) =>
    <String, dynamic>{
      'property_id': instance.propertyId,
      'total_views': instance.totalViews,
      'total_bookings': instance.totalBookings,
      'revenue': instance.revenue,
      'average_rating': instance.averageRating,
      'views_this_month': instance.viewsThisMonth,
    };
