// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BookingRequest _$BookingRequestFromJson(Map<String, dynamic> json) =>
    BookingRequest(
      bnbId: (json['bnb_id'] as num).toInt(),
      checkIn: json['check_in'] as String,
      checkOut: json['check_out'] as String,
      guests: (json['guests'] as num).toInt(),
      specialRequests: json['special_requests'] as String?,
      paymentMethod: json['payment_method'] as String,
      guestInfo: GuestInfo.fromJson(json['guest_info'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$BookingRequestToJson(BookingRequest instance) =>
    <String, dynamic>{
      'bnb_id': instance.bnbId,
      'check_in': instance.checkIn,
      'check_out': instance.checkOut,
      'guests': instance.guests,
      'special_requests': instance.specialRequests,
      'payment_method': instance.paymentMethod,
      'guest_info': instance.guestInfo,
    };

GuestInfo _$GuestInfoFromJson(Map<String, dynamic> json) => GuestInfo(
  firstName: json['first_name'] as String,
  lastName: json['last_name'] as String,
  email: json['email'] as String,
  phone: json['phone'] as String,
  countryCode: json['country_code'] as String,
);

Map<String, dynamic> _$GuestInfoToJson(GuestInfo instance) => <String, dynamic>{
  'first_name': instance.firstName,
  'last_name': instance.lastName,
  'email': instance.email,
  'phone': instance.phone,
  'country_code': instance.countryCode,
};

Booking _$BookingFromJson(Map<String, dynamic> json) => Booking(
  id: (json['id'] as num).toInt(),
  bookingNumber: json['booking_number'] as String,
  bnbId: (json['bnb_id'] as num).toInt(),
  userId: (json['user_id'] as num).toInt(),
  checkIn: json['check_in'] as String,
  checkOut: json['check_out'] as String,
  guests: (json['guests'] as num).toInt(),
  nights: (json['nights'] as num).toInt(),
  totalAmount: (json['total_amount'] as num).toDouble(),
  baseAmount: (json['base_amount'] as num).toDouble(),
  cleaningFee: (json['cleaning_fee'] as num).toDouble(),
  serviceFee: (json['service_fee'] as num).toDouble(),
  securityDeposit: (json['security_deposit'] as num).toDouble(),
  status: $enumDecode(_$BookingStatusEnumMap, json['status']),
  paymentStatus: $enumDecode(_$PaymentStatusEnumMap, json['payment_status']),
  paymentMethod: json['payment_method'] as String,
  specialRequests: json['special_requests'] as String?,
  cancellationReason: json['cancellation_reason'] as String?,
  guestInfo: GuestInfo.fromJson(json['guest_info'] as Map<String, dynamic>),
  bnb: json['bnb'] == null
      ? null
      : BookingBnb.fromJson(json['bnb'] as Map<String, dynamic>),
  user: json['user'] == null
      ? null
      : BookingUser.fromJson(json['user'] as Map<String, dynamic>),
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  confirmedAt: json['confirmed_at'] == null
      ? null
      : DateTime.parse(json['confirmed_at'] as String),
  cancelledAt: json['cancelled_at'] == null
      ? null
      : DateTime.parse(json['cancelled_at'] as String),
);

Map<String, dynamic> _$BookingToJson(Booking instance) => <String, dynamic>{
  'id': instance.id,
  'booking_number': instance.bookingNumber,
  'bnb_id': instance.bnbId,
  'user_id': instance.userId,
  'check_in': instance.checkIn,
  'check_out': instance.checkOut,
  'guests': instance.guests,
  'nights': instance.nights,
  'total_amount': instance.totalAmount,
  'base_amount': instance.baseAmount,
  'cleaning_fee': instance.cleaningFee,
  'service_fee': instance.serviceFee,
  'security_deposit': instance.securityDeposit,
  'status': _$BookingStatusEnumMap[instance.status]!,
  'payment_status': _$PaymentStatusEnumMap[instance.paymentStatus]!,
  'payment_method': instance.paymentMethod,
  'special_requests': instance.specialRequests,
  'cancellation_reason': instance.cancellationReason,
  'guest_info': instance.guestInfo,
  'bnb': instance.bnb,
  'user': instance.user,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'confirmed_at': instance.confirmedAt?.toIso8601String(),
  'cancelled_at': instance.cancelledAt?.toIso8601String(),
};

const _$BookingStatusEnumMap = {
  BookingStatus.pending: 'pending',
  BookingStatus.confirmed: 'confirmed',
  BookingStatus.cancelled: 'cancelled',
  BookingStatus.completed: 'completed',
  BookingStatus.noShow: 'noShow',
};

const _$PaymentStatusEnumMap = {
  PaymentStatus.pending: 'pending',
  PaymentStatus.paid: 'paid',
  PaymentStatus.partiallyPaid: 'partiallyPaid',
  PaymentStatus.failed: 'failed',
  PaymentStatus.refunded: 'refunded',
  PaymentStatus.partiallyRefunded: 'partiallyRefunded',
};

BookingBnb _$BookingBnbFromJson(Map<String, dynamic> json) => BookingBnb(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  address: json['address'] as String,
  city: json['city'] as String,
  state: json['state'] as String,
  country: json['country'] as String,
  imageUrl: json['image_url'] as String?,
);

Map<String, dynamic> _$BookingBnbToJson(BookingBnb instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'address': instance.address,
      'city': instance.city,
      'state': instance.state,
      'country': instance.country,
      'image_url': instance.imageUrl,
    };

BookingUser _$BookingUserFromJson(Map<String, dynamic> json) => BookingUser(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  email: json['email'] as String,
  avatar: json['avatar'] as String?,
);

Map<String, dynamic> _$BookingUserToJson(BookingUser instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'avatar': instance.avatar,
    };

BookingConfirmation _$BookingConfirmationFromJson(Map<String, dynamic> json) =>
    BookingConfirmation(
      booking: Booking.fromJson(json['booking'] as Map<String, dynamic>),
      paymentUrl: json['payment_url'] as String?,
      confirmationCode: json['confirmation_code'] as String,
    );

Map<String, dynamic> _$BookingConfirmationToJson(
  BookingConfirmation instance,
) => <String, dynamic>{
  'booking': instance.booking,
  'payment_url': instance.paymentUrl,
  'confirmation_code': instance.confirmationCode,
};

BookingModificationRequest _$BookingModificationRequestFromJson(
  Map<String, dynamic> json,
) => BookingModificationRequest(
  newCheckIn: json['new_check_in'] as String?,
  newCheckOut: json['new_check_out'] as String?,
  newGuests: (json['new_guests'] as num?)?.toInt(),
  reason: json['reason'] as String?,
);

Map<String, dynamic> _$BookingModificationRequestToJson(
  BookingModificationRequest instance,
) => <String, dynamic>{
  'new_check_in': instance.newCheckIn,
  'new_check_out': instance.newCheckOut,
  'new_guests': instance.newGuests,
  'reason': instance.reason,
};

BookingCancellationRequest _$BookingCancellationRequestFromJson(
  Map<String, dynamic> json,
) => BookingCancellationRequest(
  reason: json['reason'] as String,
  requestRefund: json['request_refund'] as bool? ?? true,
);

Map<String, dynamic> _$BookingCancellationRequestToJson(
  BookingCancellationRequest instance,
) => <String, dynamic>{
  'reason': instance.reason,
  'request_refund': instance.requestRefund,
};
