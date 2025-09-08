import 'package:json_annotation/json_annotation.dart';

part 'booking.g.dart';

/// Booking request model for creating new bookings
@JsonSerializable()
class BookingRequest {
  @JsonKey(name: 'bnb_id')
  final int bnbId;
  
  @JsonKey(name: 'check_in')
  final String checkIn;
  
  @JsonKey(name: 'check_out')
  final String checkOut;
  
  final int guests;
  
  @JsonKey(name: 'special_requests')
  final String? specialRequests;
  
  @JsonKey(name: 'payment_method')
  final String paymentMethod;
  
  @JsonKey(name: 'guest_info')
  final GuestInfo guestInfo;

  const BookingRequest({
    required this.bnbId,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    this.specialRequests,
    required this.paymentMethod,
    required this.guestInfo,
  });

  factory BookingRequest.fromJson(Map<String, dynamic> json) =>
      _$BookingRequestFromJson(json);

  Map<String, dynamic> toJson() => _$BookingRequestToJson(this);
}

/// Guest information for booking
@JsonSerializable()
class GuestInfo {
  @JsonKey(name: 'first_name')
  final String firstName;
  
  @JsonKey(name: 'last_name')
  final String lastName;
  
  final String email;
  final String phone;
  
  @JsonKey(name: 'country_code')
  final String countryCode;

  const GuestInfo({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.countryCode,
  });

  factory GuestInfo.fromJson(Map<String, dynamic> json) =>
      _$GuestInfoFromJson(json);

  Map<String, dynamic> toJson() => _$GuestInfoToJson(this);
}

/// Booking model representing a completed or pending booking
@JsonSerializable()
class Booking {
  final int id;
  
  @JsonKey(name: 'booking_number')
  final String bookingNumber;
  
  @JsonKey(name: 'bnb_id')
  final int bnbId;
  
  @JsonKey(name: 'user_id')
  final int userId;
  
  @JsonKey(name: 'check_in')
  final String checkIn;
  
  @JsonKey(name: 'check_out')
  final String checkOut;
  
  final int guests;
  final int nights;
  
  @JsonKey(name: 'total_amount')
  final double totalAmount;
  
  @JsonKey(name: 'base_amount')
  final double baseAmount;
  
  @JsonKey(name: 'cleaning_fee')
  final double cleaningFee;
  
  @JsonKey(name: 'service_fee')
  final double serviceFee;
  
  @JsonKey(name: 'security_deposit')
  final double securityDeposit;
  
  final BookingStatus status;
  
  @JsonKey(name: 'payment_status')
  final PaymentStatus paymentStatus;
  
  @JsonKey(name: 'payment_method')
  final String paymentMethod;
  
  @JsonKey(name: 'special_requests')
  final String? specialRequests;
  
  @JsonKey(name: 'cancellation_reason')
  final String? cancellationReason;
  
  @JsonKey(name: 'guest_info')
  final GuestInfo guestInfo;
  
  final BookingBnb? bnb;
  final BookingUser? user;
  
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;
  
  @JsonKey(name: 'confirmed_at')
  final DateTime? confirmedAt;
  
  @JsonKey(name: 'cancelled_at')
  final DateTime? cancelledAt;

  const Booking({
    required this.id,
    required this.bookingNumber,
    required this.bnbId,
    required this.userId,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    required this.nights,
    required this.totalAmount,
    required this.baseAmount,
    required this.cleaningFee,
    required this.serviceFee,
    required this.securityDeposit,
    required this.status,
    required this.paymentStatus,
    required this.paymentMethod,
    this.specialRequests,
    this.cancellationReason,
    required this.guestInfo,
    this.bnb,
    this.user,
    required this.createdAt,
    required this.updatedAt,
    this.confirmedAt,
    this.cancelledAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json) =>
      _$BookingFromJson(json);

  Map<String, dynamic> toJson() => _$BookingToJson(this);

  DateTime get checkInDate => DateTime.parse(checkIn);
  DateTime get checkOutDate => DateTime.parse(checkOut);

  bool get canBeCancelled {
    final now = DateTime.now();
    final checkInDate = DateTime.parse(checkIn);
    
    return status == BookingStatus.confirmed &&
           checkInDate.isAfter(now.add(const Duration(hours: 24))) &&
           paymentStatus != PaymentStatus.refunded;
  }

  bool get canBeModified {
    final now = DateTime.now();
    final checkInDate = DateTime.parse(checkIn);
    
    return status == BookingStatus.confirmed &&
           checkInDate.isAfter(now.add(const Duration(hours: 48))) &&
           paymentStatus == PaymentStatus.paid;
  }

  String get statusDisplayName => status.displayName;
  String get paymentStatusDisplayName => paymentStatus.displayName;
}

/// Simplified BNB info in booking response
@JsonSerializable()
class BookingBnb {
  final int id;
  final String name;
  final String address;
  final String city;
  final String state;
  final String country;
  
  @JsonKey(name: 'image_url')
  final String? imageUrl;

  const BookingBnb({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    this.imageUrl,
  });

  factory BookingBnb.fromJson(Map<String, dynamic> json) =>
      _$BookingBnbFromJson(json);

  Map<String, dynamic> toJson() => _$BookingBnbToJson(this);

  String get fullAddress => '$address, $city, $state, $country';
}

/// Simplified user info in booking response
@JsonSerializable()
class BookingUser {
  final int id;
  final String name;
  final String email;
  final String? avatar;

  const BookingUser({
    required this.id,
    required this.name,
    required this.email,
    this.avatar,
  });

  factory BookingUser.fromJson(Map<String, dynamic> json) =>
      _$BookingUserFromJson(json);

  Map<String, dynamic> toJson() => _$BookingUserToJson(this);
}

/// Booking confirmation response
@JsonSerializable()
class BookingConfirmation {
  final Booking booking;
  
  @JsonKey(name: 'payment_url')
  final String? paymentUrl;
  
  @JsonKey(name: 'confirmation_code')
  final String confirmationCode;

  const BookingConfirmation({
    required this.booking,
    this.paymentUrl,
    required this.confirmationCode,
  });

  factory BookingConfirmation.fromJson(Map<String, dynamic> json) =>
      _$BookingConfirmationFromJson(json);

  Map<String, dynamic> toJson() => _$BookingConfirmationToJson(this);
}

/// Booking modification request
@JsonSerializable()
class BookingModificationRequest {
  @JsonKey(name: 'new_check_in')
  final String? newCheckIn;
  
  @JsonKey(name: 'new_check_out')
  final String? newCheckOut;
  
  @JsonKey(name: 'new_guests')
  final int? newGuests;
  
  final String? reason;

  const BookingModificationRequest({
    this.newCheckIn,
    this.newCheckOut,
    this.newGuests,
    this.reason,
  });

  factory BookingModificationRequest.fromJson(Map<String, dynamic> json) =>
      _$BookingModificationRequestFromJson(json);

  Map<String, dynamic> toJson() => _$BookingModificationRequestToJson(this);
}

/// Booking cancellation request
@JsonSerializable()
class BookingCancellationRequest {
  final String reason;
  
  @JsonKey(name: 'request_refund')
  final bool requestRefund;

  const BookingCancellationRequest({
    required this.reason,
    this.requestRefund = true,
  });

  factory BookingCancellationRequest.fromJson(Map<String, dynamic> json) =>
      _$BookingCancellationRequestFromJson(json);

  Map<String, dynamic> toJson() => _$BookingCancellationRequestToJson(this);
}

/// Booking status enumeration
enum BookingStatus {
  pending,
  confirmed,
  cancelled,
  completed,
  noShow;

  String get displayName {
    switch (this) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.cancelled:
        return 'Cancelled';
      case BookingStatus.completed:
        return 'Completed';
      case BookingStatus.noShow:
        return 'No Show';
    }
  }

  String get apiValue {
    return name;
  }
}

/// Payment status enumeration
enum PaymentStatus {
  pending,
  paid,
  partiallyPaid,
  failed,
  refunded,
  partiallyRefunded;

  String get displayName {
    switch (this) {
      case PaymentStatus.pending:
        return 'Pending Payment';
      case PaymentStatus.paid:
        return 'Paid';
      case PaymentStatus.partiallyPaid:
        return 'Partially Paid';
      case PaymentStatus.failed:
        return 'Payment Failed';
      case PaymentStatus.refunded:
        return 'Refunded';
      case PaymentStatus.partiallyRefunded:
        return 'Partially Refunded';
    }
  }

  String get apiValue {
    switch (this) {
      case PaymentStatus.partiallyPaid:
        return 'partially_paid';
      case PaymentStatus.partiallyRefunded:
        return 'partially_refunded';
      default:
        return name;
    }
  }
}

/// Booking filter options
class BookingFilter {
  final BookingStatus? status;
  final PaymentStatus? paymentStatus;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? bnbName;
  final String? guestName;

  const BookingFilter({
    this.status,
    this.paymentStatus,
    this.startDate,
    this.endDate,
    this.bnbName,
    this.guestName,
  });

  BookingFilter copyWith({
    BookingStatus? status,
    PaymentStatus? paymentStatus,
    DateTime? startDate,
    DateTime? endDate,
    String? bnbName,
    String? guestName,
  }) {
    return BookingFilter(
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      bnbName: bnbName ?? this.bnbName,
      guestName: guestName ?? this.guestName,
    );
  }

  bool get hasActiveFilters {
    return status != null ||
           paymentStatus != null ||
           startDate != null ||
           endDate != null ||
           (bnbName != null && bnbName!.isNotEmpty) ||
           (guestName != null && guestName!.isNotEmpty);
  }

  Map<String, String> toQueryParameters() {
    final params = <String, String>{};
    
    if (status != null) params['status'] = status!.apiValue;
    if (paymentStatus != null) params['payment_status'] = paymentStatus!.apiValue;
    if (startDate != null) params['start_date'] = _formatDate(startDate!);
    if (endDate != null) params['end_date'] = _formatDate(endDate!);
    if (bnbName != null && bnbName!.isNotEmpty) params['bnb_name'] = bnbName!;
    if (guestName != null && guestName!.isNotEmpty) params['guest_name'] = guestName!;
    
    return params;
  }

  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
           '${date.month.toString().padLeft(2, '0')}-'
           '${date.day.toString().padLeft(2, '0')}';
  }
}