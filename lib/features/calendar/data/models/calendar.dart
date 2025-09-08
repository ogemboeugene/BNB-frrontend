import 'package:json_annotation/json_annotation.dart';

part 'calendar.g.dart';

/// Calendar/availability response model
@JsonSerializable()
class CalendarData {
  final BnbCalendarInfo bnb;
  final List<CalendarDay> calendar;

  const CalendarData({
    required this.bnb,
    required this.calendar,
  });

  factory CalendarData.fromJson(Map<String, dynamic> json) =>
      _$CalendarDataFromJson(json);

  Map<String, dynamic> toJson() => _$CalendarDataToJson(this);
}

/// BNB info in calendar response
@JsonSerializable()
class BnbCalendarInfo {
  final int id;
  final String name;
  
  @JsonKey(name: 'default_price')
  final String defaultPrice;
  
  @JsonKey(name: 'default_availability')
  final bool defaultAvailability;

  const BnbCalendarInfo({
    required this.id,
    required this.name,
    required this.defaultPrice,
    required this.defaultAvailability,
  });

  factory BnbCalendarInfo.fromJson(Map<String, dynamic> json) =>
      _$BnbCalendarInfoFromJson(json);

  Map<String, dynamic> toJson() => _$BnbCalendarInfoToJson(this);
}

/// Individual calendar day data
@JsonSerializable()
class CalendarDay {
  final String date;
  
  @JsonKey(name: 'is_available')
  final bool isAvailable;
  
  @JsonKey(name: 'price_override')
  final String? priceOverride;
  
  @JsonKey(name: 'effective_price')
  final String effectivePrice;
  
  final String? reason;

  const CalendarDay({
    required this.date,
    required this.isAvailable,
    this.priceOverride,
    required this.effectivePrice,
    this.reason,
  });

  factory CalendarDay.fromJson(Map<String, dynamic> json) =>
      _$CalendarDayFromJson(json);

  Map<String, dynamic> toJson() => _$CalendarDayToJson(this);

  DateTime get dateTime => DateTime.parse(date);
  double get price => double.parse(effectivePrice);
  double? get overridePrice => priceOverride != null ? double.parse(priceOverride!) : null;

  CalendarDay copyWith({
    String? date,
    bool? isAvailable,
    String? priceOverride,
    String? effectivePrice,
    String? reason,
  }) {
    return CalendarDay(
      date: date ?? this.date,
      isAvailable: isAvailable ?? this.isAvailable,
      priceOverride: priceOverride ?? this.priceOverride,
      effectivePrice: effectivePrice ?? this.effectivePrice,
      reason: reason ?? this.reason,
    );
  }
}

/// Availability check request model
@JsonSerializable()
class AvailabilityCheckRequest {
  @JsonKey(name: 'check_in')
  final String checkIn;
  
  @JsonKey(name: 'check_out')
  final String checkOut;

  const AvailabilityCheckRequest({
    required this.checkIn,
    required this.checkOut,
  });

  factory AvailabilityCheckRequest.fromJson(Map<String, dynamic> json) =>
      _$AvailabilityCheckRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AvailabilityCheckRequestToJson(this);
}

/// Availability check response model
@JsonSerializable()
class AvailabilityCheckResponse {
  @JsonKey(name: 'is_available')
  final bool isAvailable;
  
  @JsonKey(name: 'check_in')
  final String checkIn;
  
  @JsonKey(name: 'check_out')
  final String checkOut;
  
  final int nights;
  
  @JsonKey(name: 'total_price')
  final double totalPrice;
  
  @JsonKey(name: 'average_price_per_night')
  final double averagePricePerNight;
  
  @JsonKey(name: 'price_breakdown')
  final List<PriceBreakdown> priceBreakdown;

  const AvailabilityCheckResponse({
    required this.isAvailable,
    required this.checkIn,
    required this.checkOut,
    required this.nights,
    required this.totalPrice,
    required this.averagePricePerNight,
    required this.priceBreakdown,
  });

  factory AvailabilityCheckResponse.fromJson(Map<String, dynamic> json) =>
      _$AvailabilityCheckResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AvailabilityCheckResponseToJson(this);

  DateTime get checkInDate => DateTime.parse(checkIn);
  DateTime get checkOutDate => DateTime.parse(checkOut);
}

/// Price breakdown for availability check
@JsonSerializable()
class PriceBreakdown {
  final String date;
  final double price;

  const PriceBreakdown({
    required this.date,
    required this.price,
  });

  factory PriceBreakdown.fromJson(Map<String, dynamic> json) =>
      _$PriceBreakdownFromJson(json);

  Map<String, dynamic> toJson() => _$PriceBreakdownToJson(this);

  DateTime get dateTime => DateTime.parse(date);
}

/// Calendar update request model
@JsonSerializable()
class CalendarUpdateRequest {
  final List<CalendarUpdateDate> dates;

  const CalendarUpdateRequest({
    required this.dates,
  });

  factory CalendarUpdateRequest.fromJson(Map<String, dynamic> json) =>
      _$CalendarUpdateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CalendarUpdateRequestToJson(this);
}

/// Individual date update in calendar update request
@JsonSerializable()
class CalendarUpdateDate {
  final String date;
  
  @JsonKey(name: 'is_available')
  final bool isAvailable;
  
  @JsonKey(name: 'price_override')
  final double? priceOverride;

  const CalendarUpdateDate({
    required this.date,
    required this.isAvailable,
    this.priceOverride,
  });

  factory CalendarUpdateDate.fromJson(Map<String, dynamic> json) =>
      _$CalendarUpdateDateFromJson(json);

  Map<String, dynamic> toJson() => _$CalendarUpdateDateToJson(this);
}

/// Block dates request model
@JsonSerializable()
class BlockDatesRequest {
  @JsonKey(name: 'start_date')
  final String startDate;
  
  @JsonKey(name: 'end_date')
  final String endDate;
  
  final String reason;

  const BlockDatesRequest({
    required this.startDate,
    required this.endDate,
    required this.reason,
  });

  factory BlockDatesRequest.fromJson(Map<String, dynamic> json) =>
      _$BlockDatesRequestFromJson(json);

  Map<String, dynamic> toJson() => _$BlockDatesRequestToJson(this);
}

/// Calendar view mode enum
enum CalendarViewMode {
  month,
  week,
  day;

  String get displayName {
    switch (this) {
      case CalendarViewMode.month:
        return 'Month';
      case CalendarViewMode.week:
        return 'Week';
      case CalendarViewMode.day:
        return 'Day';
    }
  }
}

/// Calendar filter options
class CalendarFilter {
  final bool? showAvailableOnly;
  final bool? showBlockedOnly;
  final bool? showWithPriceOverrides;
  final DateTime? startDate;
  final DateTime? endDate;

  const CalendarFilter({
    this.showAvailableOnly,
    this.showBlockedOnly,
    this.showWithPriceOverrides,
    this.startDate,
    this.endDate,
  });

  CalendarFilter copyWith({
    bool? showAvailableOnly,
    bool? showBlockedOnly,
    bool? showWithPriceOverrides,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return CalendarFilter(
      showAvailableOnly: showAvailableOnly ?? this.showAvailableOnly,
      showBlockedOnly: showBlockedOnly ?? this.showBlockedOnly,
      showWithPriceOverrides: showWithPriceOverrides ?? this.showWithPriceOverrides,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }

  bool get hasActiveFilters {
    return showAvailableOnly == true ||
           showBlockedOnly == true ||
           showWithPriceOverrides == true ||
           startDate != null ||
           endDate != null;
  }
}