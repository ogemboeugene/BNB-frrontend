import 'package:json_annotation/json_annotation.dart';

part 'bnb.g.dart';

/// Main BNB model representing a bed and breakfast listing
@JsonSerializable()
class Bnb {
  final int? id;
  final String name;
  final String description;
  final String address;
  final String city;
  final String state;
  final String country;
  
  @JsonKey(name: 'postal_code')
  final String postalCode;
  
  final double latitude;
  final double longitude;
  
  @JsonKey(name: 'max_guests')
  final int maxGuests;
  
  final int bedrooms;
  final int bathrooms;
  
  @JsonKey(name: 'price_per_night')
  final double pricePerNight;
  
  @JsonKey(name: 'security_deposit')
  final double? securityDeposit;
  
  @JsonKey(name: 'cleaning_fee')
  final double? cleaningFee;
  
  @JsonKey(name: 'service_fee')
  final double? serviceFee;
  
  final List<String> amenities;
  final List<String> rules;
  final List<BnbImage> images;
  
  @JsonKey(name: 'check_in_time')
  final String checkInTime;
  
  @JsonKey(name: 'check_out_time')
  final String checkOutTime;
  
  @JsonKey(name: 'minimum_stay_nights')
  final int minimumStayNights;
  
  @JsonKey(name: 'maximum_stay_nights')
  final int? maximumStayNights;
  
  @JsonKey(name: 'instant_booking')
  final bool instantBooking;
  
  @JsonKey(name: 'is_active')
  final bool isActive;
  
  @JsonKey(name: 'is_featured')
  final bool isFeatured;
  
  @JsonKey(name: 'approval_status')
  final String approvalStatus; // pending, approved, rejected
  
  @JsonKey(name: 'owner_id')
  final int? ownerId;
  
  @JsonKey(name: 'caretaker_id')
  final int? caretakerId;
  
  final BnbOwner? owner;
  final BnbCaretaker? caretaker;
  
  @JsonKey(name: 'average_rating')
  final double? averageRating;
  
  @JsonKey(name: 'reviews_count')
  final int reviewsCount;
  
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  const Bnb({
    this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.postalCode,
    required this.latitude,
    required this.longitude,
    required this.maxGuests,
    required this.bedrooms,
    required this.bathrooms,
    required this.pricePerNight,
    this.securityDeposit,
    this.cleaningFee,
    this.serviceFee,
    this.amenities = const [],
    this.rules = const [],
    this.images = const [],
    required this.checkInTime,
    required this.checkOutTime,
    this.minimumStayNights = 1,
    this.maximumStayNights,
    this.instantBooking = false,
    this.isActive = true,
    this.isFeatured = false,
    this.approvalStatus = 'pending',
    this.ownerId,
    this.caretakerId,
    this.owner,
    this.caretaker,
    this.averageRating,
    this.reviewsCount = 0,
    this.createdAt,
    this.updatedAt,
  });

  factory Bnb.fromJson(Map<String, dynamic> json) => _$BnbFromJson(json);
  Map<String, dynamic> toJson() => _$BnbToJson(this);

  /// Create a copy of this BNB with updated fields
  Bnb copyWith({
    int? id,
    String? name,
    String? description,
    String? address,
    String? city,
    String? state,
    String? country,
    String? postalCode,
    double? latitude,
    double? longitude,
    int? maxGuests,
    int? bedrooms,
    int? bathrooms,
    double? pricePerNight,
    double? securityDeposit,
    double? cleaningFee,
    double? serviceFee,
    List<String>? amenities,
    List<String>? rules,
    List<BnbImage>? images,
    String? checkInTime,
    String? checkOutTime,
    int? minimumStayNights,
    int? maximumStayNights,
    bool? instantBooking,
    bool? isActive,
    bool? isFeatured,
    String? approvalStatus,
    int? ownerId,
    int? caretakerId,
    BnbOwner? owner,
    BnbCaretaker? caretaker,
    double? averageRating,
    int? reviewsCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Bnb(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      postalCode: postalCode ?? this.postalCode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      maxGuests: maxGuests ?? this.maxGuests,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      pricePerNight: pricePerNight ?? this.pricePerNight,
      securityDeposit: securityDeposit ?? this.securityDeposit,
      cleaningFee: cleaningFee ?? this.cleaningFee,
      serviceFee: serviceFee ?? this.serviceFee,
      amenities: amenities ?? this.amenities,
      rules: rules ?? this.rules,
      images: images ?? this.images,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      minimumStayNights: minimumStayNights ?? this.minimumStayNights,
      maximumStayNights: maximumStayNights ?? this.maximumStayNights,
      instantBooking: instantBooking ?? this.instantBooking,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      ownerId: ownerId ?? this.ownerId,
      caretakerId: caretakerId ?? this.caretakerId,
      owner: owner ?? this.owner,
      caretaker: caretaker ?? this.caretaker,
      averageRating: averageRating ?? this.averageRating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Get total price for a booking including fees
  double getTotalPrice(int nights) {
    double total = pricePerNight * nights;
    if (cleaningFee != null) total += cleaningFee!;
    if (serviceFee != null) total += serviceFee!;
    return total;
  }

  /// Check if this BNB is available for booking
  bool get isAvailableForBooking {
    return isActive && approvalStatus == 'approved';
  }

  /// Get formatted address
  String get fullAddress {
    return '$address, $city, $state $postalCode, $country';
  }

  @override
  String toString() {
    return 'Bnb(id: $id, name: $name, city: $city, pricePerNight: $pricePerNight)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Bnb && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// BNB Image model
@JsonSerializable()
class BnbImage {
  final int? id;
  final String url;
  final String? caption;
  
  @JsonKey(name: 'is_primary')
  final bool isPrimary;
  
  @JsonKey(name: 'sort_order')
  final int sortOrder;

  const BnbImage({
    this.id,
    required this.url,
    this.caption,
    this.isPrimary = false,
    this.sortOrder = 0,
  });

  factory BnbImage.fromJson(Map<String, dynamic> json) => _$BnbImageFromJson(json);
  Map<String, dynamic> toJson() => _$BnbImageToJson(this);

  BnbImage copyWith({
    int? id,
    String? url,
    String? caption,
    bool? isPrimary,
    int? sortOrder,
  }) {
    return BnbImage(
      id: id ?? this.id,
      url: url ?? this.url,
      caption: caption ?? this.caption,
      isPrimary: isPrimary ?? this.isPrimary,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

/// BNB Owner model (simplified)
@JsonSerializable()
class BnbOwner {
  final int id;
  final String name;
  final String email;
  
  @JsonKey(name: 'profile_image')
  final String? profileImage;
  
  @JsonKey(name: 'joined_date')
  final DateTime joinedDate;

  const BnbOwner({
    required this.id,
    required this.name,
    required this.email,
    this.profileImage,
    required this.joinedDate,
  });

  factory BnbOwner.fromJson(Map<String, dynamic> json) => _$BnbOwnerFromJson(json);
  Map<String, dynamic> toJson() => _$BnbOwnerToJson(this);
}

/// BNB Caretaker model (simplified)
@JsonSerializable()
class BnbCaretaker {
  final int id;
  final String name;
  final String email;
  final String? phone;
  
  @JsonKey(name: 'profile_image')
  final String? profileImage;
  
  @JsonKey(name: 'is_available')
  final bool isAvailable;

  const BnbCaretaker({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.profileImage,
    this.isAvailable = true,
  });

  factory BnbCaretaker.fromJson(Map<String, dynamic> json) => _$BnbCaretakerFromJson(json);
  Map<String, dynamic> toJson() => _$BnbCaretakerToJson(this);
}

/// Request model for creating/updating BNB
@JsonSerializable()
class BnbRequest {
  final String name;
  final String description;
  final String address;
  final String city;
  final String state;
  final String country;
  
  @JsonKey(name: 'postal_code')
  final String postalCode;
  
  final double latitude;
  final double longitude;
  
  @JsonKey(name: 'max_guests')
  final int maxGuests;
  
  final int bedrooms;
  final int bathrooms;
  
  @JsonKey(name: 'price_per_night')
  final double pricePerNight;
  
  @JsonKey(name: 'security_deposit')
  final double? securityDeposit;
  
  @JsonKey(name: 'cleaning_fee')
  final double? cleaningFee;
  
  @JsonKey(name: 'service_fee')
  final double? serviceFee;
  
  final List<String> amenities;
  final List<String> rules;
  
  @JsonKey(name: 'check_in_time')
  final String checkInTime;
  
  @JsonKey(name: 'check_out_time')
  final String checkOutTime;
  
  @JsonKey(name: 'minimum_stay_nights')
  final int minimumStayNights;
  
  @JsonKey(name: 'maximum_stay_nights')
  final int? maximumStayNights;
  
  @JsonKey(name: 'instant_booking')
  final bool instantBooking;
  
  @JsonKey(name: 'caretaker_id')
  final int? caretakerId;

  const BnbRequest({
    required this.name,
    required this.description,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.postalCode,
    required this.latitude,
    required this.longitude,
    required this.maxGuests,
    required this.bedrooms,
    required this.bathrooms,
    required this.pricePerNight,
    this.securityDeposit,
    this.cleaningFee,
    this.serviceFee,
    this.amenities = const [],
    this.rules = const [],
    required this.checkInTime,
    required this.checkOutTime,
    this.minimumStayNights = 1,
    this.maximumStayNights,
    this.instantBooking = false,
    this.caretakerId,
  });

  factory BnbRequest.fromJson(Map<String, dynamic> json) => _$BnbRequestFromJson(json);
  Map<String, dynamic> toJson() => _$BnbRequestToJson(this);

  /// Create BnbRequest from existing Bnb
  factory BnbRequest.fromBnb(Bnb bnb) {
    return BnbRequest(
      name: bnb.name,
      description: bnb.description,
      address: bnb.address,
      city: bnb.city,
      state: bnb.state,
      country: bnb.country,
      postalCode: bnb.postalCode,
      latitude: bnb.latitude,
      longitude: bnb.longitude,
      maxGuests: bnb.maxGuests,
      bedrooms: bnb.bedrooms,
      bathrooms: bnb.bathrooms,
      pricePerNight: bnb.pricePerNight,
      securityDeposit: bnb.securityDeposit,
      cleaningFee: bnb.cleaningFee,
      serviceFee: bnb.serviceFee,
      amenities: bnb.amenities,
      rules: bnb.rules,
      checkInTime: bnb.checkInTime,
      checkOutTime: bnb.checkOutTime,
      minimumStayNights: bnb.minimumStayNights,
      maximumStayNights: bnb.maximumStayNights,
      instantBooking: bnb.instantBooking,
      caretakerId: bnb.caretakerId,
    );
  }
}

/// BNB filters for searching
@JsonSerializable()
class BnbFilters {
  final String? city;
  final String? state;
  final String? country;
  
  // Additional search properties
  final String? location;
  final String? propertyType;
  final int guests;
  final int bedrooms;
  final int bathrooms;
  final bool instantBook;
  
  @JsonKey(name: 'min_price')
  final double? minPrice;
  
  @JsonKey(name: 'max_price')
  final double? maxPrice;
  
  @JsonKey(name: 'min_guests')
  final int? minGuests;
  
  @JsonKey(name: 'min_bedrooms')
  final int? minBedrooms;
  
  @JsonKey(name: 'min_bathrooms')
  final int? minBathrooms;
  
  final List<String>? amenities;
  
  @JsonKey(name: 'instant_booking')
  final bool? instantBooking;
  
  @JsonKey(name: 'is_featured')
  final bool? isFeatured;
  
  @JsonKey(name: 'check_in')
  final DateTime? checkIn;
  
  @JsonKey(name: 'check_out')
  final DateTime? checkOut;
  
  final String? searchQuery;

  const BnbFilters({
    this.city,
    this.state,
    this.country,
    this.location,
    this.propertyType,
    this.guests = 1,
    this.bedrooms = 0,
    this.bathrooms = 0,
    this.instantBook = false,
    this.minPrice,
    this.maxPrice,
    this.minGuests,
    this.minBedrooms,
    this.minBathrooms,
    this.amenities,
    this.instantBooking,
    this.isFeatured,
    this.checkIn,
    this.checkOut,
    this.searchQuery,
  });

  factory BnbFilters.fromJson(Map<String, dynamic> json) => _$BnbFiltersFromJson(json);
  Map<String, dynamic> toJson() => _$BnbFiltersToJson(this);

  /// Convert to query parameters for API calls
  Map<String, dynamic> toQueryParams() {
    final Map<String, dynamic> params = {};
    
    if (city != null) params['city'] = city;
    if (state != null) params['state'] = state;
    if (country != null) params['country'] = country;
    if (location != null) params['location'] = location;
    if (propertyType != null) params['property_type'] = propertyType;
    if (guests > 1) params['guests'] = guests;
    if (bedrooms > 0) params['bedrooms'] = bedrooms;
    if (bathrooms > 0) params['bathrooms'] = bathrooms;
    if (instantBook) params['instant_book'] = instantBook;
    if (minPrice != null) params['min_price'] = minPrice;
    if (maxPrice != null) params['max_price'] = maxPrice;
    if (minGuests != null) params['min_guests'] = minGuests;
    if (minBedrooms != null) params['min_bedrooms'] = minBedrooms;
    if (minBathrooms != null) params['min_bathrooms'] = minBathrooms;
    if (amenities != null && amenities!.isNotEmpty) {
      params['amenities'] = amenities!.join(',');
    }
    if (instantBooking != null) params['instant_booking'] = instantBooking;
    if (isFeatured != null) params['is_featured'] = isFeatured;
    if (checkIn != null) params['check_in'] = checkIn!.toIso8601String();
    if (checkOut != null) params['check_out'] = checkOut!.toIso8601String();
    
    return params;
  }

  BnbFilters copyWith({
    String? city,
    String? state,
    String? country,
    String? location,
    String? propertyType,
    int? guests,
    int? bedrooms,
    int? bathrooms,
    bool? instantBook,
    double? minPrice,
    double? maxPrice,
    int? minGuests,
    int? minBedrooms,
    int? minBathrooms,
    List<String>? amenities,
    bool? instantBooking,
    bool? isFeatured,
    DateTime? checkIn,
    DateTime? checkOut,
    String? searchQuery,
  }) {
    return BnbFilters(
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      location: location ?? this.location,
      propertyType: propertyType ?? this.propertyType,
      guests: guests ?? this.guests,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      instantBook: instantBook ?? this.instantBook,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      minGuests: minGuests ?? this.minGuests,
      minBedrooms: minBedrooms ?? this.minBedrooms,
      minBathrooms: minBathrooms ?? this.minBathrooms,
      amenities: amenities ?? this.amenities,
      instantBooking: instantBooking ?? this.instantBooking,
      isFeatured: isFeatured ?? this.isFeatured,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
