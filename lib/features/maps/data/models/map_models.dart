import '../../../bnb/data/models/bnb.dart';

/// Model for nearby search request parameters
class NearbySearchParams {
  final double latitude;
  final double longitude;
  final double radius; // in kilometers
  final double? minPrice;
  final double? maxPrice;
  final int? minGuests;
  final String? propertyType;
  final List<String>? amenities;
  final bool? instantBooking;
  final int limit;

  const NearbySearchParams({
    required this.latitude,
    required this.longitude,
    this.radius = 10.0,
    this.minPrice,
    this.maxPrice,
    this.minGuests,
    this.propertyType,
    this.amenities,
    this.instantBooking,
    this.limit = 50,
  });

  factory NearbySearchParams.fromJson(Map<String, dynamic> json) {
    return NearbySearchParams(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      radius: (json['radius'] as num?)?.toDouble() ?? 10.0,
      minPrice: (json['min_price'] as num?)?.toDouble(),
      maxPrice: (json['max_price'] as num?)?.toDouble(),
      minGuests: json['min_guests'] as int?,
      propertyType: json['property_type'] as String?,
      amenities: (json['amenities'] as List<dynamic>?)?.cast<String>(),
      instantBooking: json['instant_booking'] as bool?,
      limit: json['limit'] as int? ?? 50,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'radius': radius,
      'min_price': minPrice,
      'max_price': maxPrice,
      'min_guests': minGuests,
      'property_type': propertyType,
      'amenities': amenities,
      'instant_booking': instantBooking,
      'limit': limit,
    };
  }

  /// Convert to query parameters for API requests
  Map<String, String> toQueryParams() {
    final params = <String, String>{
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'radius': radius.toString(),
      'limit': limit.toString(),
    };

    if (minPrice != null) params['min_price'] = minPrice.toString();
    if (maxPrice != null) params['max_price'] = maxPrice.toString();
    if (minGuests != null) params['min_guests'] = minGuests.toString();
    if (propertyType != null) params['property_type'] = propertyType!;
    if (amenities != null && amenities!.isNotEmpty) {
      params['amenities'] = amenities!.join(',');
    }
    if (instantBooking != null) params['instant_booking'] = instantBooking.toString();

    return params;
  }
}

/// Model for map marker data
class MapMarker {
  final int id;
  final String name;
  final double latitude;
  final double longitude;
  final double pricePerNight;
  final String? imageUrl;
  final double? averageRating;
  final bool isAvailable;
  final bool isFeatured;

  const MapMarker({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.pricePerNight,
    this.imageUrl,
    this.averageRating,
    required this.isAvailable,
    this.isFeatured = false,
  });

  factory MapMarker.fromJson(Map<String, dynamic> json) {
    return MapMarker(
      id: json['id'] as int,
      name: json['name'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      pricePerNight: (json['price_per_night'] as num).toDouble(),
      imageUrl: json['image_url'] as String?,
      averageRating: (json['average_rating'] as num?)?.toDouble(),
      isAvailable: json['is_available'] as bool,
      isFeatured: json['is_featured'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'price_per_night': pricePerNight,
      'image_url': imageUrl,
      'average_rating': averageRating,
      'is_available': isAvailable,
      'is_featured': isFeatured,
    };
  }

  /// Create MapMarker from BNB
  factory MapMarker.fromBnb(Bnb bnb) {
    return MapMarker(
      id: bnb.id!,
      name: bnb.name,
      latitude: bnb.latitude,
      longitude: bnb.longitude,
      pricePerNight: bnb.pricePerNight,
      imageUrl: bnb.images.isNotEmpty ? bnb.images.first.url : null,
      averageRating: bnb.averageRating,
      isAvailable: bnb.isAvailableForBooking,
      isFeatured: bnb.isFeatured,
    );
  }
}

/// Model for map clustering data
class MapCluster {
  final double latitude;
  final double longitude;
  final int count;
  final double minPrice;
  final double maxPrice;
  final double averagePrice;
  final List<MapMarker>? markers; // Only for small clusters

  const MapCluster({
    required this.latitude,
    required this.longitude,
    required this.count,
    required this.minPrice,
    required this.maxPrice,
    required this.averagePrice,
    this.markers,
  });

  factory MapCluster.fromJson(Map<String, dynamic> json) {
    return MapCluster(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      count: json['count'] as int,
      minPrice: (json['min_price'] as num).toDouble(),
      maxPrice: (json['max_price'] as num).toDouble(),
      averagePrice: (json['average_price'] as num).toDouble(),
      markers: (json['markers'] as List<dynamic>?)
          ?.map((e) => MapMarker.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'count': count,
      'min_price': minPrice,
      'max_price': maxPrice,
      'average_price': averagePrice,
      'markers': markers?.map((e) => e.toJson()).toList(),
    };
  }

  /// Check if this is a single marker or cluster
  bool get isSingleMarker => count == 1;

  /// Get formatted price range for display
  String get priceRange {
    if (minPrice == maxPrice) {
      return '\$${minPrice.toStringAsFixed(0)}';
    }
    return '\$${minPrice.toStringAsFixed(0)} - \$${maxPrice.toStringAsFixed(0)}';
  }
}

/// Response model for map data
class MapDataResponse {
  final List<MapMarker> markers;
  final List<MapCluster> clusters;
  final int totalResults;
  final MapBounds bounds;

  const MapDataResponse({
    required this.markers,
    required this.clusters,
    required this.totalResults,
    required this.bounds,
  });

  factory MapDataResponse.fromJson(Map<String, dynamic> json) {
    return MapDataResponse(
      markers: (json['markers'] as List<dynamic>)
          .map((e) => MapMarker.fromJson(e as Map<String, dynamic>))
          .toList(),
      clusters: (json['clusters'] as List<dynamic>)
          .map((e) => MapCluster.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalResults: json['total_results'] as int,
      bounds: MapBounds.fromJson(json['bounds'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'markers': markers.map((e) => e.toJson()).toList(),
      'clusters': clusters.map((e) => e.toJson()).toList(),
      'total_results': totalResults,
      'bounds': bounds.toJson(),
    };
  }
}

/// Model for map bounds
class MapBounds {
  final double northLat;
  final double southLat;
  final double eastLng;
  final double westLng;

  const MapBounds({
    required this.northLat,
    required this.southLat,
    required this.eastLng,
    required this.westLng,
  });

  factory MapBounds.fromJson(Map<String, dynamic> json) {
    return MapBounds(
      northLat: (json['north_lat'] as num).toDouble(),
      southLat: (json['south_lat'] as num).toDouble(),
      eastLng: (json['east_lng'] as num).toDouble(),
      westLng: (json['west_lng'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'north_lat': northLat,
      'south_lat': southLat,
      'east_lng': eastLng,
      'west_lng': westLng,
    };
  }

  /// Calculate center point of bounds
  MapPoint get center {
    return MapPoint(
      latitude: (northLat + southLat) / 2,
      longitude: (eastLng + westLng) / 2,
    );
  }

  /// Calculate zoom level based on bounds
  double calculateZoom() {
    final latDiff = northLat - southLat;
    final lngDiff = eastLng - westLng;
    final maxDiff = latDiff > lngDiff ? latDiff : lngDiff;
    
    if (maxDiff > 10) return 5.0;
    if (maxDiff > 5) return 7.0;
    if (maxDiff > 2) return 9.0;
    if (maxDiff > 1) return 11.0;
    if (maxDiff > 0.5) return 13.0;
    return 15.0;
  }
}

/// Simple model for geographic points
class MapPoint {
  final double latitude;
  final double longitude;

  const MapPoint({
    required this.latitude,
    required this.longitude,
  });

  factory MapPoint.fromJson(Map<String, dynamic> json) {
    return MapPoint(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  @override
  String toString() => 'MapPoint(lat: $latitude, lng: $longitude)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MapPoint && 
           other.latitude == latitude && 
           other.longitude == longitude;
  }

  @override
  int get hashCode => latitude.hashCode ^ longitude.hashCode;
}

/// Model for location search suggestions
class LocationSuggestion {
  final String name;
  final String description;
  final double latitude;
  final double longitude;
  final String country;
  final String? state;
  final String? city;

  const LocationSuggestion({
    required this.name,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.country,
    this.state,
    this.city,
  });

  factory LocationSuggestion.fromJson(Map<String, dynamic> json) {
    return LocationSuggestion(
      name: json['name'] as String,
      description: json['description'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      country: json['country'] as String,
      state: json['state'] as String?,
      city: json['city'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'country': country,
      'state': state,
      'city': city,
    };
  }

  /// Get formatted display name
  String get displayName {
    if (city != null && state != null) {
      return '$name, $city, $state';
    } else if (city != null) {
      return '$name, $city';
    } else if (state != null) {
      return '$name, $state';
    }
    return '$name, $country';
  }
}

/// Model for place search results
class PlaceSearchResult {
  final String placeId;
  final String name;
  final String description;
  final double latitude;
  final double longitude;
  final String? address;
  final String? photoReference;
  final double? rating;
  final List<String>? types;

  const PlaceSearchResult({
    required this.placeId,
    required this.name,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.address,
    this.photoReference,
    this.rating,
    this.types,
  });

  factory PlaceSearchResult.fromJson(Map<String, dynamic> json) {
    return PlaceSearchResult(
      placeId: json['place_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String?,
      photoReference: json['photo_reference'] as String?,
      rating: (json['rating'] as num?)?.toDouble(),
      types: (json['types'] as List<dynamic>?)?.cast<String>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'place_id': placeId,
      'name': name,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'photo_reference': photoReference,
      'rating': rating,
      'types': types,
    };
  }

  /// Get formatted display text for UI
  String get displayText {
    if (address != null) {
      return '$name\n$address';
    }
    return '$name\n$description';
  }
}