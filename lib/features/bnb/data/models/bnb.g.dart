// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bnb.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Bnb _$BnbFromJson(Map<String, dynamic> json) => Bnb(
  id: (json['id'] as num?)?.toInt(),
  name: json['name'] as String,
  description: json['description'] as String,
  address: json['address'] as String,
  city: json['city'] as String,
  state: json['state'] as String,
  country: json['country'] as String,
  postalCode: json['postal_code'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  maxGuests: (json['max_guests'] as num).toInt(),
  bedrooms: (json['bedrooms'] as num).toInt(),
  bathrooms: (json['bathrooms'] as num).toInt(),
  pricePerNight: (json['price_per_night'] as num).toDouble(),
  securityDeposit: (json['security_deposit'] as num?)?.toDouble(),
  cleaningFee: (json['cleaning_fee'] as num?)?.toDouble(),
  serviceFee: (json['service_fee'] as num?)?.toDouble(),
  amenities:
      (json['amenities'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  rules:
      (json['rules'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  images:
      (json['images'] as List<dynamic>?)
          ?.map((e) => BnbImage.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  checkInTime: json['check_in_time'] as String,
  checkOutTime: json['check_out_time'] as String,
  minimumStayNights: (json['minimum_stay_nights'] as num?)?.toInt() ?? 1,
  maximumStayNights: (json['maximum_stay_nights'] as num?)?.toInt(),
  instantBooking: json['instant_booking'] as bool? ?? false,
  isActive: json['is_active'] as bool? ?? true,
  isFeatured: json['is_featured'] as bool? ?? false,
  approvalStatus: json['approval_status'] as String? ?? 'pending',
  ownerId: (json['owner_id'] as num?)?.toInt(),
  caretakerId: (json['caretaker_id'] as num?)?.toInt(),
  owner: json['owner'] == null
      ? null
      : BnbOwner.fromJson(json['owner'] as Map<String, dynamic>),
  caretaker: json['caretaker'] == null
      ? null
      : BnbCaretaker.fromJson(json['caretaker'] as Map<String, dynamic>),
  averageRating: (json['average_rating'] as num?)?.toDouble(),
  reviewsCount: (json['reviews_count'] as num?)?.toInt() ?? 0,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$BnbToJson(Bnb instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'address': instance.address,
  'city': instance.city,
  'state': instance.state,
  'country': instance.country,
  'postal_code': instance.postalCode,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'max_guests': instance.maxGuests,
  'bedrooms': instance.bedrooms,
  'bathrooms': instance.bathrooms,
  'price_per_night': instance.pricePerNight,
  'security_deposit': instance.securityDeposit,
  'cleaning_fee': instance.cleaningFee,
  'service_fee': instance.serviceFee,
  'amenities': instance.amenities,
  'rules': instance.rules,
  'images': instance.images,
  'check_in_time': instance.checkInTime,
  'check_out_time': instance.checkOutTime,
  'minimum_stay_nights': instance.minimumStayNights,
  'maximum_stay_nights': instance.maximumStayNights,
  'instant_booking': instance.instantBooking,
  'is_active': instance.isActive,
  'is_featured': instance.isFeatured,
  'approval_status': instance.approvalStatus,
  'owner_id': instance.ownerId,
  'caretaker_id': instance.caretakerId,
  'owner': instance.owner,
  'caretaker': instance.caretaker,
  'average_rating': instance.averageRating,
  'reviews_count': instance.reviewsCount,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};

BnbImage _$BnbImageFromJson(Map<String, dynamic> json) => BnbImage(
  id: (json['id'] as num?)?.toInt(),
  url: json['url'] as String,
  caption: json['caption'] as String?,
  isPrimary: json['is_primary'] as bool? ?? false,
  sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$BnbImageToJson(BnbImage instance) => <String, dynamic>{
  'id': instance.id,
  'url': instance.url,
  'caption': instance.caption,
  'is_primary': instance.isPrimary,
  'sort_order': instance.sortOrder,
};

BnbOwner _$BnbOwnerFromJson(Map<String, dynamic> json) => BnbOwner(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  email: json['email'] as String,
  profileImage: json['profile_image'] as String?,
  joinedDate: DateTime.parse(json['joined_date'] as String),
);

Map<String, dynamic> _$BnbOwnerToJson(BnbOwner instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'email': instance.email,
  'profile_image': instance.profileImage,
  'joined_date': instance.joinedDate.toIso8601String(),
};

BnbCaretaker _$BnbCaretakerFromJson(Map<String, dynamic> json) => BnbCaretaker(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  email: json['email'] as String,
  phone: json['phone'] as String?,
  profileImage: json['profile_image'] as String?,
  isAvailable: json['is_available'] as bool? ?? true,
);

Map<String, dynamic> _$BnbCaretakerToJson(BnbCaretaker instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'phone': instance.phone,
      'profile_image': instance.profileImage,
      'is_available': instance.isAvailable,
    };

BnbRequest _$BnbRequestFromJson(Map<String, dynamic> json) => BnbRequest(
  name: json['name'] as String,
  description: json['description'] as String,
  address: json['address'] as String,
  city: json['city'] as String,
  state: json['state'] as String,
  country: json['country'] as String,
  postalCode: json['postal_code'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  maxGuests: (json['max_guests'] as num).toInt(),
  bedrooms: (json['bedrooms'] as num).toInt(),
  bathrooms: (json['bathrooms'] as num).toInt(),
  pricePerNight: (json['price_per_night'] as num).toDouble(),
  securityDeposit: (json['security_deposit'] as num?)?.toDouble(),
  cleaningFee: (json['cleaning_fee'] as num?)?.toDouble(),
  serviceFee: (json['service_fee'] as num?)?.toDouble(),
  amenities:
      (json['amenities'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  rules:
      (json['rules'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  checkInTime: json['check_in_time'] as String,
  checkOutTime: json['check_out_time'] as String,
  minimumStayNights: (json['minimum_stay_nights'] as num?)?.toInt() ?? 1,
  maximumStayNights: (json['maximum_stay_nights'] as num?)?.toInt(),
  instantBooking: json['instant_booking'] as bool? ?? false,
  caretakerId: (json['caretaker_id'] as num?)?.toInt(),
);

Map<String, dynamic> _$BnbRequestToJson(BnbRequest instance) =>
    <String, dynamic>{
      'name': instance.name,
      'description': instance.description,
      'address': instance.address,
      'city': instance.city,
      'state': instance.state,
      'country': instance.country,
      'postal_code': instance.postalCode,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'max_guests': instance.maxGuests,
      'bedrooms': instance.bedrooms,
      'bathrooms': instance.bathrooms,
      'price_per_night': instance.pricePerNight,
      'security_deposit': instance.securityDeposit,
      'cleaning_fee': instance.cleaningFee,
      'service_fee': instance.serviceFee,
      'amenities': instance.amenities,
      'rules': instance.rules,
      'check_in_time': instance.checkInTime,
      'check_out_time': instance.checkOutTime,
      'minimum_stay_nights': instance.minimumStayNights,
      'maximum_stay_nights': instance.maximumStayNights,
      'instant_booking': instance.instantBooking,
      'caretaker_id': instance.caretakerId,
    };

BnbFilters _$BnbFiltersFromJson(Map<String, dynamic> json) => BnbFilters(
  city: json['city'] as String?,
  state: json['state'] as String?,
  country: json['country'] as String?,
  location: json['location'] as String?,
  propertyType: json['propertyType'] as String?,
  guests: (json['guests'] as num?)?.toInt() ?? 1,
  bedrooms: (json['bedrooms'] as num?)?.toInt() ?? 0,
  bathrooms: (json['bathrooms'] as num?)?.toInt() ?? 0,
  instantBook: json['instantBook'] as bool? ?? false,
  minPrice: (json['min_price'] as num?)?.toDouble(),
  maxPrice: (json['max_price'] as num?)?.toDouble(),
  minGuests: (json['min_guests'] as num?)?.toInt(),
  minBedrooms: (json['min_bedrooms'] as num?)?.toInt(),
  minBathrooms: (json['min_bathrooms'] as num?)?.toInt(),
  amenities: (json['amenities'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  instantBooking: json['instant_booking'] as bool?,
  isFeatured: json['is_featured'] as bool?,
  checkIn: json['check_in'] == null
      ? null
      : DateTime.parse(json['check_in'] as String),
  checkOut: json['check_out'] == null
      ? null
      : DateTime.parse(json['check_out'] as String),
  searchQuery: json['searchQuery'] as String?,
);

Map<String, dynamic> _$BnbFiltersToJson(BnbFilters instance) =>
    <String, dynamic>{
      'city': instance.city,
      'state': instance.state,
      'country': instance.country,
      'location': instance.location,
      'propertyType': instance.propertyType,
      'guests': instance.guests,
      'bedrooms': instance.bedrooms,
      'bathrooms': instance.bathrooms,
      'instantBook': instance.instantBook,
      'min_price': instance.minPrice,
      'max_price': instance.maxPrice,
      'min_guests': instance.minGuests,
      'min_bedrooms': instance.minBedrooms,
      'min_bathrooms': instance.minBathrooms,
      'amenities': instance.amenities,
      'instant_booking': instance.instantBooking,
      'is_featured': instance.isFeatured,
      'check_in': instance.checkIn?.toIso8601String(),
      'check_out': instance.checkOut?.toIso8601String(),
      'searchQuery': instance.searchQuery,
    };
