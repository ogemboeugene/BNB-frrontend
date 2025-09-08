

/// Simple BNB model matching the backend API response structure
class SimpleBnb {
  final int id;
  final String name;
  final String description;
  final String location;
  final double pricePerNight;
  final int bedrooms;
  final int bathrooms;
  final int maxGuests;
  final bool availability;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SimpleBnb({
    required this.id,
    required this.name,
    required this.description,
    required this.location,
    required this.pricePerNight,
    required this.bedrooms,
    required this.bathrooms,
    required this.maxGuests,
    required this.availability,
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create BNB from JSON (backend API format)
  factory SimpleBnb.fromJson(Map<String, dynamic> json) {
    return SimpleBnb(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      location: (json['location'] as Map<String, dynamic>?)?['address'] as String? ?? 'Unknown location',
      pricePerNight: double.parse((json['pricing'] as Map<String, dynamic>?)?['price_per_night'] as String? ?? '0'),
      bedrooms: (json['capacity'] as Map<String, dynamic>?)?['bedrooms'] as int? ?? 1,
      bathrooms: (json['capacity'] as Map<String, dynamic>?)?['bathrooms'] as int? ?? 1,
      maxGuests: (json['capacity'] as Map<String, dynamic>?)?['max_guests'] as int? ?? 2,
      availability: (json['availability'] as Map<String, dynamic>?)?['is_available'] as bool? ?? true,
      imageUrl: (json['media'] as Map<String, dynamic>?)?['image_url'] as String?,
      createdAt: DateTime.parse((json['metadata'] as Map<String, dynamic>?)?['created_at'] as String? ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse((json['metadata'] as Map<String, dynamic>?)?['updated_at'] as String? ?? DateTime.now().toIso8601String()),
    );
  }

  /// Convert BNB to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'location': location,
      'price_per_night': pricePerNight,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'max_guests': maxGuests,
      'availability': availability,
      'image_url': imageUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Create a copy with updated fields
  SimpleBnb copyWith({
    int? id,
    String? name,
    String? description,
    String? location,
    double? pricePerNight,
    int? bedrooms,
    int? bathrooms,
    int? maxGuests,
    bool? availability,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SimpleBnb(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      location: location ?? this.location,
      pricePerNight: pricePerNight ?? this.pricePerNight,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      maxGuests: maxGuests ?? this.maxGuests,
      availability: availability ?? this.availability,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Get formatted price
  String get formattedPrice => 'KES ${pricePerNight.toStringAsFixed(0)}';

  /// Get availability status
  String get availabilityStatus => availability ? 'Available' : 'Not Available';

  /// Get formatted creation date
  String get formattedCreatedAt {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    
    if (difference.inDays > 7) {
      return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else {
      return 'Just now';
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SimpleBnb && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'SimpleBnb(id: $id, name: $name, location: $location, price: $pricePerNight, available: $availability)';
  }
}

/// Paginated BNB response model
class PaginatedSimpleBnbResponse {
  final List<SimpleBnb> data;
  final Map<String, dynamic> meta;

  const PaginatedSimpleBnbResponse({
    required this.data,
    required this.meta,
  });

  factory PaginatedSimpleBnbResponse.fromJson(Map<String, dynamic> json) {
    return PaginatedSimpleBnbResponse(
      data: (json['data'] as List<dynamic>)
          .map((item) => SimpleBnb.fromJson(item as Map<String, dynamic>))
          .toList(),
      meta: json['meta'] as Map<String, dynamic>,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data.map((bnb) => bnb.toJson()).toList(),
      'meta': meta,
    };
  }
}