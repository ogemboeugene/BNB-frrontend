// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SearchCriteria _$SearchCriteriaFromJson(Map<String, dynamic> json) =>
    SearchCriteria(
      query: json['query'] as String?,
      location: json['location'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      radius: (json['radius'] as num?)?.toDouble(),
      checkIn: json['check_in'] as String?,
      checkOut: json['check_out'] as String?,
      guests: (json['guests'] as num?)?.toInt(),
      bedrooms: (json['bedrooms'] as num?)?.toInt(),
      bathrooms: (json['bathrooms'] as num?)?.toInt(),
      minPrice: (json['min_price'] as num?)?.toDouble(),
      maxPrice: (json['max_price'] as num?)?.toDouble(),
      propertyTypes: (json['property_types'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      amenities: (json['amenities'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      hostLanguages: (json['host_languages'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      instantBook: json['instant_book'] as bool?,
      superHost: json['super_host'] as bool?,
      freeCancellation: json['free_cancellation'] as bool?,
      wifiAvailable: json['wifi_available'] as bool?,
      parkingAvailable: json['parking_available'] as bool?,
      petFriendly: json['pet_friendly'] as bool?,
      accessibilityFeatures: json['accessibility_features'] as bool?,
      businessTravelReady: json['business_travel_ready'] as bool?,
      familyFriendly: json['family_friendly'] as bool?,
      ratingMin: (json['rating_min'] as num?)?.toDouble(),
      ratingMax: (json['rating_max'] as num?)?.toDouble(),
      reviewCountMin: (json['review_count_min'] as num?)?.toInt(),
      sortBy: json['sort_by'] as String?,
      sortOrder: json['sort_order'] as String?,
    );

Map<String, dynamic> _$SearchCriteriaToJson(SearchCriteria instance) =>
    <String, dynamic>{
      'query': instance.query,
      'location': instance.location,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'radius': instance.radius,
      'check_in': instance.checkIn,
      'check_out': instance.checkOut,
      'guests': instance.guests,
      'bedrooms': instance.bedrooms,
      'bathrooms': instance.bathrooms,
      'min_price': instance.minPrice,
      'max_price': instance.maxPrice,
      'property_types': instance.propertyTypes,
      'amenities': instance.amenities,
      'host_languages': instance.hostLanguages,
      'instant_book': instance.instantBook,
      'super_host': instance.superHost,
      'free_cancellation': instance.freeCancellation,
      'wifi_available': instance.wifiAvailable,
      'parking_available': instance.parkingAvailable,
      'pet_friendly': instance.petFriendly,
      'accessibility_features': instance.accessibilityFeatures,
      'business_travel_ready': instance.businessTravelReady,
      'family_friendly': instance.familyFriendly,
      'rating_min': instance.ratingMin,
      'rating_max': instance.ratingMax,
      'review_count_min': instance.reviewCountMin,
      'sort_by': instance.sortBy,
      'sort_order': instance.sortOrder,
    };

SearchHistoryItem _$SearchHistoryItemFromJson(Map<String, dynamic> json) =>
    SearchHistoryItem(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      criteria: SearchCriteria.fromJson(
        json['criteria'] as Map<String, dynamic>,
      ),
      createdAt: DateTime.parse(json['created_at'] as String),
      resultCount: (json['result_count'] as num).toInt(),
    );

Map<String, dynamic> _$SearchHistoryItemToJson(SearchHistoryItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'criteria': instance.criteria,
      'created_at': instance.createdAt.toIso8601String(),
      'result_count': instance.resultCount,
    };

SearchSuggestion _$SearchSuggestionFromJson(Map<String, dynamic> json) =>
    SearchSuggestion(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      type: $enumDecode(_$SearchSuggestionTypeEnumMap, json['type']),
      data: json['data'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$SearchSuggestionToJson(SearchSuggestion instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'subtitle': instance.subtitle,
      'type': _$SearchSuggestionTypeEnumMap[instance.type]!,
      'data': instance.data,
    };

const _$SearchSuggestionTypeEnumMap = {
  SearchSuggestionType.location: 'location',
  SearchSuggestionType.property: 'property',
  SearchSuggestionType.amenity: 'amenity',
  SearchSuggestionType.recent: 'recent',
};
