import 'bnb.dart';

/// Featured BNB model that matches the actual API response structure
class FeaturedBnb {
  final int id;
  final String name;
  final String description;
  final BnbLocation location;
  final BnbPricing pricing;
  final BnbCapacity capacity;
  final BnbFeatures features;
  final BnbAvailability availability;
  final BnbRating rating;
  final BnbMedia media;
  final BnbStats stats;
  final BnbMetadata metadata;

  const FeaturedBnb({
    required this.id,
    required this.name,
    required this.description,
    required this.location,
    required this.pricing,
    required this.capacity,
    required this.features,
    required this.availability,
    required this.rating,
    required this.media,
    required this.stats,
    required this.metadata,
  });

  factory FeaturedBnb.fromJson(Map<String, dynamic> json) {
    return FeaturedBnb(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      location: BnbLocation.fromJson(json['location'] as Map<String, dynamic>),
      pricing: BnbPricing.fromJson(json['pricing'] as Map<String, dynamic>),
      capacity: BnbCapacity.fromJson(json['capacity'] as Map<String, dynamic>),
      features: BnbFeatures.fromJson(json['features'] as Map<String, dynamic>),
      availability: BnbAvailability.fromJson(json['availability'] as Map<String, dynamic>),
      rating: BnbRating.fromJson(json['rating'] as Map<String, dynamic>),
      media: BnbMedia.fromJson(json['media'] as Map<String, dynamic>),
      stats: BnbStats.fromJson(json['stats'] as Map<String, dynamic>),
      metadata: BnbMetadata.fromJson(json['metadata'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'location': location.toJson(),
      'pricing': pricing.toJson(),
      'capacity': capacity.toJson(),
      'features': features.toJson(),
      'availability': availability.toJson(),
      'rating': rating.toJson(),
      'media': media.toJson(),
      'stats': stats.toJson(),
      'metadata': metadata.toJson(),
    };
  }

  /// Convert FeaturedBnb to legacy Bnb format for compatibility
  /// This is a simplified conversion - some fields may be missing or have default values
  Bnb toBnb() {
    return Bnb(
      id: id,
      name: name,
      description: description,
      address: location.address,
      city: location.address.split(',').first.trim(), // Extract city from address
      state: location.address.split(',').length > 1 ? location.address.split(',')[1].trim() : '',
      country: location.address.split(',').last.trim(),
      postalCode: '',
      latitude: double.parse(location.latitude),
      longitude: double.parse(location.longitude),
      pricePerNight: double.parse(pricing.pricePerNight),
      bedrooms: capacity.bedrooms,
      bathrooms: capacity.bathrooms,
      maxGuests: capacity.maxGuests,
      amenities: features.amenities,
      rules: [], // Default empty list
      images: media.imageUrl.isNotEmpty ? [
        BnbImage(
          id: 1,
          url: media.imageUrl,
          caption: '',
        )
      ] : [],
      checkInTime: '15:00', // Default values
      checkOutTime: '11:00',
      minimumStayNights: 1,
      maximumStayNights: null,
      instantBooking: availability.isAvailable,
      isActive: availability.isAvailable,
      isFeatured: true,
      approvalStatus: 'approved',
      ownerId: null,
      caretakerId: null,
      owner: null,
      caretaker: null,
      averageRating: double.tryParse(rating.averageRating),
      reviewsCount: rating.totalReviews,
      cleaningFee: null,
      serviceFee: null,
      createdAt: metadata.createdAt,
      updatedAt: metadata.updatedAt,
    );
  }
}

class BnbLocation {
  final String address;
  final String latitude;
  final String longitude;

  const BnbLocation({
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  factory BnbLocation.fromJson(Map<String, dynamic> json) {
    return BnbLocation(
      address: json['address'] as String,
      latitude: json['latitude'] as String,
      longitude: json['longitude'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

class BnbPricing {
  final String pricePerNight;
  final String currency;
  final String formattedPrice;

  const BnbPricing({
    required this.pricePerNight,
    required this.currency,
    required this.formattedPrice,
  });

  factory BnbPricing.fromJson(Map<String, dynamic> json) {
    return BnbPricing(
      pricePerNight: json['price_per_night'] as String,
      currency: json['currency'] as String,
      formattedPrice: json['formatted_price'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'price_per_night': pricePerNight,
      'currency': currency,
      'formatted_price': formattedPrice,
    };
  }
}

class BnbCapacity {
  final int bedrooms;
  final int bathrooms;
  final int maxGuests;

  const BnbCapacity({
    required this.bedrooms,
    required this.bathrooms,
    required this.maxGuests,
  });

  factory BnbCapacity.fromJson(Map<String, dynamic> json) {
    return BnbCapacity(
      bedrooms: json['bedrooms'] as int,
      bathrooms: json['bathrooms'] as int,
      maxGuests: json['max_guests'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'max_guests': maxGuests,
    };
  }
}

class BnbFeatures {
  final List<String> amenities;

  const BnbFeatures({
    required this.amenities,
  });

  factory BnbFeatures.fromJson(Map<String, dynamic> json) {
    return BnbFeatures(
      amenities: List<String>.from(json['amenities'] as List),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amenities': amenities,
    };
  }
}

class BnbAvailability {
  final bool isAvailable;
  final String status;

  const BnbAvailability({
    required this.isAvailable,
    required this.status,
  });

  factory BnbAvailability.fromJson(Map<String, dynamic> json) {
    return BnbAvailability(
      isAvailable: json['is_available'] as bool,
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'is_available': isAvailable,
      'status': status,
    };
  }
}

class BnbRating {
  final String averageRating;
  final int totalReviews;

  const BnbRating({
    required this.averageRating,
    required this.totalReviews,
  });

  factory BnbRating.fromJson(Map<String, dynamic> json) {
    return BnbRating(
      averageRating: json['average_rating'] as String,
      totalReviews: json['total_reviews'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'average_rating': averageRating,
      'total_reviews': totalReviews,
    };
  }
}

class BnbMedia {
  final String imageUrl;

  const BnbMedia({
    required this.imageUrl,
  });

  factory BnbMedia.fromJson(Map<String, dynamic> json) {
    return BnbMedia(
      imageUrl: json['image_url'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'image_url': imageUrl,
    };
  }
}

class BnbStats {
  final int viewCount;

  const BnbStats({
    required this.viewCount,
  });

  factory BnbStats.fromJson(Map<String, dynamic> json) {
    return BnbStats(
      viewCount: json['view_count'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'view_count': viewCount,
    };
  }
}

class BnbMetadata {
  final DateTime createdAt;
  final DateTime updatedAt;
  final String lastModified;

  const BnbMetadata({
    required this.createdAt,
    required this.updatedAt,
    required this.lastModified,
  });

  factory BnbMetadata.fromJson(Map<String, dynamic> json) {
    return BnbMetadata(
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      lastModified: json['last_modified'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'last_modified': lastModified,
    };
  }
}

/// Response wrapper for paginated featured BNBs
class PaginatedFeaturedBnbResponse {
  final List<FeaturedBnb> data;
  final Map<String, dynamic>? meta;

  const PaginatedFeaturedBnbResponse({
    required this.data,
    this.meta,
  });

  factory PaginatedFeaturedBnbResponse.fromJson(Map<String, dynamic> json) {
    return PaginatedFeaturedBnbResponse(
      data: (json['data'] as List)
          .map((item) => FeaturedBnb.fromJson(item as Map<String, dynamic>))
          .toList(),
      meta: json['meta'] as Map<String, dynamic>?,
    );
  }
}