import 'simple_bnb.dart';

/// Request models for creating and updating BNBs
class SimpleBnbRequest {
  final String name;
  final String description;
  final String location;
  final double pricePerNight;
  final int bedrooms;
  final int bathrooms;
  final int maxGuests;
  final bool availability;
  final String? imageUrl;

  const SimpleBnbRequest({
    required this.name,
    required this.description,
    required this.location,
    required this.pricePerNight,
    required this.bedrooms,
    required this.bathrooms,
    required this.maxGuests,
    required this.availability,
    this.imageUrl,
  });

  /// Convert to JSON for API requests
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'location': location,
      'price_per_night': pricePerNight,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'max_guests': maxGuests,
      'availability': availability,
      if (imageUrl != null && imageUrl!.isNotEmpty) 'image_url': imageUrl,
    };
  }

  /// Create from SimpleBnb for editing
  factory SimpleBnbRequest.fromBnb(SimpleBnb bnb) {
    return SimpleBnbRequest(
      name: bnb.name,
      description: bnb.description,
      location: bnb.location,
      pricePerNight: bnb.pricePerNight,
      bedrooms: bnb.bedrooms,
      bathrooms: bnb.bathrooms,
      maxGuests: bnb.maxGuests,
      availability: bnb.availability,
      imageUrl: bnb.imageUrl,
    );
  }

  /// Create a copy with updated values
  SimpleBnbRequest copyWith({
    String? name,
    String? description,
    String? location,
    double? pricePerNight,
    int? bedrooms,
    int? bathrooms,
    int? maxGuests,
    bool? availability,
    String? imageUrl,
  }) {
    return SimpleBnbRequest(
      name: name ?? this.name,
      description: description ?? this.description,
      location: location ?? this.location,
      pricePerNight: pricePerNight ?? this.pricePerNight,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      maxGuests: maxGuests ?? this.maxGuests,
      availability: availability ?? this.availability,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  @override
  String toString() {
    return 'SimpleBnbRequest{name: $name, location: $location, price: $pricePerNight}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SimpleBnbRequest &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          description == other.description &&
          location == other.location &&
          pricePerNight == other.pricePerNight &&
          bedrooms == other.bedrooms &&
          bathrooms == other.bathrooms &&
          maxGuests == other.maxGuests &&
          availability == other.availability &&
          imageUrl == other.imageUrl;

  @override
  int get hashCode =>
      name.hashCode ^
      description.hashCode ^
      location.hashCode ^
      pricePerNight.hashCode ^
      bedrooms.hashCode ^
      bathrooms.hashCode ^
      maxGuests.hashCode ^
      availability.hashCode ^
      imageUrl.hashCode;
}

/// Request model for updating BNB availability only
class BnbAvailabilityRequest {
  final bool availability;

  const BnbAvailabilityRequest({
    required this.availability,
  });

  Map<String, dynamic> toJson() {
    return {
      'availability': availability,
    };
  }
}

/// Request model for updating BNB images
class BnbImageRequest {
  final String imageUrl;

  const BnbImageRequest({
    required this.imageUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'image_url': imageUrl,
    };
  }
}