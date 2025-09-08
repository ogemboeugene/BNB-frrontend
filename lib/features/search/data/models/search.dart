import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

part 'search.g.dart';

/// Advanced search criteria model
@JsonSerializable()
class SearchCriteria {
  final String? query;
  final String? location;
  final double? latitude;
  final double? longitude;
  final double? radius; // in kilometers
  
  @JsonKey(name: 'check_in')
  final String? checkIn;
  
  @JsonKey(name: 'check_out')
  final String? checkOut;
  
  final int? guests;
  final int? bedrooms;
  final int? bathrooms;
  
  @JsonKey(name: 'min_price')
  final double? minPrice;
  
  @JsonKey(name: 'max_price')
  final double? maxPrice;
  
  @JsonKey(name: 'property_types')
  final List<String>? propertyTypes;
  
  final List<String>? amenities;
  
  @JsonKey(name: 'host_languages')
  final List<String>? hostLanguages;
  
  @JsonKey(name: 'instant_book')
  final bool? instantBook;
  
  @JsonKey(name: 'super_host')
  final bool? superHost;
  
  @JsonKey(name: 'free_cancellation')
  final bool? freeCancellation;
  
  @JsonKey(name: 'wifi_available')
  final bool? wifiAvailable;
  
  @JsonKey(name: 'parking_available')
  final bool? parkingAvailable;
  
  @JsonKey(name: 'pet_friendly')
  final bool? petFriendly;
  
  @JsonKey(name: 'accessibility_features')
  final bool? accessibilityFeatures;
  
  @JsonKey(name: 'business_travel_ready')
  final bool? businessTravelReady;
  
  @JsonKey(name: 'family_friendly')
  final bool? familyFriendly;
  
  @JsonKey(name: 'rating_min')
  final double? ratingMin;
  
  @JsonKey(name: 'rating_max')
  final double? ratingMax;
  
  @JsonKey(name: 'review_count_min')
  final int? reviewCountMin;
  
  @JsonKey(name: 'sort_by')
  final String? sortBy;
  
  @JsonKey(name: 'sort_order')
  final String? sortOrder;

  const SearchCriteria({
    this.query,
    this.location,
    this.latitude,
    this.longitude,
    this.radius,
    this.checkIn,
    this.checkOut,
    this.guests,
    this.bedrooms,
    this.bathrooms,
    this.minPrice,
    this.maxPrice,
    this.propertyTypes,
    this.amenities,
    this.hostLanguages,
    this.instantBook,
    this.superHost,
    this.freeCancellation,
    this.wifiAvailable,
    this.parkingAvailable,
    this.petFriendly,
    this.accessibilityFeatures,
    this.businessTravelReady,
    this.familyFriendly,
    this.ratingMin,
    this.ratingMax,
    this.reviewCountMin,
    this.sortBy,
    this.sortOrder,
  });

  factory SearchCriteria.fromJson(Map<String, dynamic> json) =>
      _$SearchCriteriaFromJson(json);

  Map<String, dynamic> toJson() => _$SearchCriteriaToJson(this);

  SearchCriteria copyWith({
    String? query,
    String? location,
    double? latitude,
    double? longitude,
    double? radius,
    String? checkIn,
    String? checkOut,
    int? guests,
    int? bedrooms,
    int? bathrooms,
    double? minPrice,
    double? maxPrice,
    List<String>? propertyTypes,
    List<String>? amenities,
    List<String>? hostLanguages,
    bool? instantBook,
    bool? superHost,
    bool? freeCancellation,
    bool? wifiAvailable,
    bool? parkingAvailable,
    bool? petFriendly,
    bool? accessibilityFeatures,
    bool? businessTravelReady,
    bool? familyFriendly,
    double? ratingMin,
    double? ratingMax,
    int? reviewCountMin,
    String? sortBy,
    String? sortOrder,
  }) {
    return SearchCriteria(
      query: query ?? this.query,
      location: location ?? this.location,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radius: radius ?? this.radius,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      guests: guests ?? this.guests,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      propertyTypes: propertyTypes ?? this.propertyTypes,
      amenities: amenities ?? this.amenities,
      hostLanguages: hostLanguages ?? this.hostLanguages,
      instantBook: instantBook ?? this.instantBook,
      superHost: superHost ?? this.superHost,
      freeCancellation: freeCancellation ?? this.freeCancellation,
      wifiAvailable: wifiAvailable ?? this.wifiAvailable,
      parkingAvailable: parkingAvailable ?? this.parkingAvailable,
      petFriendly: petFriendly ?? this.petFriendly,
      accessibilityFeatures: accessibilityFeatures ?? this.accessibilityFeatures,
      businessTravelReady: businessTravelReady ?? this.businessTravelReady,
      familyFriendly: familyFriendly ?? this.familyFriendly,
      ratingMin: ratingMin ?? this.ratingMin,
      ratingMax: ratingMax ?? this.ratingMax,
      reviewCountMin: reviewCountMin ?? this.reviewCountMin,
      sortBy: sortBy ?? this.sortBy,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  bool get isEmpty {
    return query == null &&
           location == null &&
           latitude == null &&
           longitude == null &&
           checkIn == null &&
           checkOut == null &&
           guests == null &&
           bedrooms == null &&
           bathrooms == null &&
           minPrice == null &&
           maxPrice == null &&
           (propertyTypes?.isEmpty ?? true) &&
           (amenities?.isEmpty ?? true) &&
           (hostLanguages?.isEmpty ?? true) &&
           instantBook == null &&
           superHost == null &&
           freeCancellation == null &&
           wifiAvailable == null &&
           parkingAvailable == null &&
           petFriendly == null &&
           accessibilityFeatures == null &&
           businessTravelReady == null &&
           familyFriendly == null &&
           ratingMin == null &&
           ratingMax == null &&
           reviewCountMin == null;
  }

  int get activeFilterCount {
    int count = 0;
    if (query?.isNotEmpty == true) count++;
    if (location?.isNotEmpty == true) count++;
    if (checkIn != null) count++;
    if (checkOut != null) count++;
    if (guests != null) count++;
    if (bedrooms != null) count++;
    if (bathrooms != null) count++;
    if (minPrice != null) count++;
    if (maxPrice != null) count++;
    if (propertyTypes?.isNotEmpty == true) count++;
    if (amenities?.isNotEmpty == true) count++;
    if (hostLanguages?.isNotEmpty == true) count++;
    if (instantBook == true) count++;
    if (superHost == true) count++;
    if (freeCancellation == true) count++;
    if (wifiAvailable == true) count++;
    if (parkingAvailable == true) count++;
    if (petFriendly == true) count++;
    if (accessibilityFeatures == true) count++;
    if (businessTravelReady == true) count++;
    if (familyFriendly == true) count++;
    if (ratingMin != null) count++;
    if (ratingMax != null) count++;
    if (reviewCountMin != null) count++;
    return count;
  }

  Map<String, String> toQueryParameters() {
    final params = <String, String>{};
    
    if (query?.isNotEmpty == true) params['query'] = query!;
    if (location?.isNotEmpty == true) params['location'] = location!;
    if (latitude != null) params['latitude'] = latitude.toString();
    if (longitude != null) params['longitude'] = longitude.toString();
    if (radius != null) params['radius'] = radius.toString();
    if (checkIn != null) params['check_in'] = checkIn!;
    if (checkOut != null) params['check_out'] = checkOut!;
    if (guests != null) params['guests'] = guests.toString();
    if (bedrooms != null) params['bedrooms'] = bedrooms.toString();
    if (bathrooms != null) params['bathrooms'] = bathrooms.toString();
    if (minPrice != null) params['min_price'] = minPrice.toString();
    if (maxPrice != null) params['max_price'] = maxPrice.toString();
    if (propertyTypes?.isNotEmpty == true) params['property_types'] = propertyTypes!.join(',');
    if (amenities?.isNotEmpty == true) params['amenities'] = amenities!.join(',');
    if (hostLanguages?.isNotEmpty == true) params['host_languages'] = hostLanguages!.join(',');
    if (instantBook == true) params['instant_book'] = 'true';
    if (superHost == true) params['super_host'] = 'true';
    if (freeCancellation == true) params['free_cancellation'] = 'true';
    if (wifiAvailable == true) params['wifi_available'] = 'true';
    if (parkingAvailable == true) params['parking_available'] = 'true';
    if (petFriendly == true) params['pet_friendly'] = 'true';
    if (accessibilityFeatures == true) params['accessibility_features'] = 'true';
    if (businessTravelReady == true) params['business_travel_ready'] = 'true';
    if (familyFriendly == true) params['family_friendly'] = 'true';
    if (ratingMin != null) params['rating_min'] = ratingMin.toString();
    if (ratingMax != null) params['rating_max'] = ratingMax.toString();
    if (reviewCountMin != null) params['review_count_min'] = reviewCountMin.toString();
    if (sortBy?.isNotEmpty == true) params['sort_by'] = sortBy!;
    if (sortOrder?.isNotEmpty == true) params['sort_order'] = sortOrder!;
    
    return params;
  }
}

/// Search history item
@JsonSerializable()
class SearchHistoryItem {
  final int id;
  final String title;
  final SearchCriteria criteria;
  
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  
  @JsonKey(name: 'result_count')
  final int resultCount;

  const SearchHistoryItem({
    required this.id,
    required this.title,
    required this.criteria,
    required this.createdAt,
    required this.resultCount,
  });

  factory SearchHistoryItem.fromJson(Map<String, dynamic> json) =>
      _$SearchHistoryItemFromJson(json);

  Map<String, dynamic> toJson() => _$SearchHistoryItemToJson(this);
}

/// Search suggestion model
@JsonSerializable()
class SearchSuggestion {
  final String id;
  final String title;
  final String subtitle;
  final SearchSuggestionType type;
  final Map<String, dynamic>? data;

  const SearchSuggestion({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    this.data,
  });

  factory SearchSuggestion.fromJson(Map<String, dynamic> json) =>
      _$SearchSuggestionFromJson(json);

  Map<String, dynamic> toJson() => _$SearchSuggestionToJson(this);
}

/// Types of search suggestions
enum SearchSuggestionType {
  location,
  property,
  amenity,
  recent;

  String get displayName {
    switch (this) {
      case SearchSuggestionType.location:
        return 'Location';
      case SearchSuggestionType.property:
        return 'Property';
      case SearchSuggestionType.amenity:
        return 'Amenity';
      case SearchSuggestionType.recent:
        return 'Recent';
    }
  }

  IconData get icon {
    switch (this) {
      case SearchSuggestionType.location:
        return Icons.location_on;
      case SearchSuggestionType.property:
        return Icons.home;
      case SearchSuggestionType.amenity:
        return Icons.star;
      case SearchSuggestionType.recent:
        return Icons.history;
    }
  }
}

/// Sort options for search results
enum SearchSortOption {
  relevance('relevance', 'Relevance'),
  priceAsc('price', 'Price: Low to High'),
  priceDesc('price', 'Price: High to Low'),
  ratingDesc('rating', 'Rating: High to Low'),
  reviewsDesc('reviews', 'Most Reviewed'),
  distanceAsc('distance', 'Distance: Nearest First'),
  newestFirst('created_at', 'Newest First');

  const SearchSortOption(this.field, this.displayName);
  
  final String field;
  final String displayName;

  String get order {
    switch (this) {
      case SearchSortOption.priceAsc:
      case SearchSortOption.distanceAsc:
        return 'asc';
      case SearchSortOption.priceDesc:
      case SearchSortOption.ratingDesc:
      case SearchSortOption.reviewsDesc:
      case SearchSortOption.newestFirst:
        return 'desc';
      case SearchSortOption.relevance:
        return 'desc';
    }
  }
}

/// Property type filter options
enum PropertyType {
  house('house', 'House'),
  apartment('apartment', 'Apartment'),
  condo('condo', 'Condo'),
  townhouse('townhouse', 'Townhouse'),
  villa('villa', 'Villa'),
  studio('studio', 'Studio'),
  loft('loft', 'Loft'),
  cabin('cabin', 'Cabin'),
  cottage('cottage', 'Cottage'),
  other('other', 'Other');

  const PropertyType(this.value, this.displayName);
  
  final String value;
  final String displayName;
}

/// Amenity filter options
enum AmenityType {
  wifi('wifi', 'WiFi'),
  parking('parking', 'Parking'),
  pool('pool', 'Pool'),
  gym('gym', 'Gym'),
  kitchen('kitchen', 'Kitchen'),
  washer('washer', 'Washer'),
  dryer('dryer', 'Dryer'),
  airConditioning('air_conditioning', 'Air Conditioning'),
  heating('heating', 'Heating'),
  hotTub('hot_tub', 'Hot Tub'),
  fireplace('fireplace', 'Fireplace'),
  balcony('balcony', 'Balcony'),
  patio('patio', 'Patio'),
  bbqGrill('bbq_grill', 'BBQ Grill'),
  beachAccess('beach_access', 'Beach Access'),
  mountainView('mountain_view', 'Mountain View'),
  oceanView('ocean_view', 'Ocean View'),
  cityView('city_view', 'City View'),
  petFriendly('pet_friendly', 'Pet Friendly'),
  smokingAllowed('smoking_allowed', 'Smoking Allowed');

  const AmenityType(this.value, this.displayName);
  
  final String value;
  final String displayName;
}