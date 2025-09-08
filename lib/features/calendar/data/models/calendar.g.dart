// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CalendarData _$CalendarDataFromJson(Map<String, dynamic> json) => CalendarData(
  bnb: BnbCalendarInfo.fromJson(json['bnb'] as Map<String, dynamic>),
  calendar: (json['calendar'] as List<dynamic>)
      .map((e) => CalendarDay.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$CalendarDataToJson(CalendarData instance) =>
    <String, dynamic>{'bnb': instance.bnb, 'calendar': instance.calendar};

BnbCalendarInfo _$BnbCalendarInfoFromJson(Map<String, dynamic> json) =>
    BnbCalendarInfo(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      defaultPrice: json['default_price'] as String,
      defaultAvailability: json['default_availability'] as bool,
    );

Map<String, dynamic> _$BnbCalendarInfoToJson(BnbCalendarInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'default_price': instance.defaultPrice,
      'default_availability': instance.defaultAvailability,
    };

CalendarDay _$CalendarDayFromJson(Map<String, dynamic> json) => CalendarDay(
  date: json['date'] as String,
  isAvailable: json['is_available'] as bool,
  priceOverride: json['price_override'] as String?,
  effectivePrice: json['effective_price'] as String,
  reason: json['reason'] as String?,
);

Map<String, dynamic> _$CalendarDayToJson(CalendarDay instance) =>
    <String, dynamic>{
      'date': instance.date,
      'is_available': instance.isAvailable,
      'price_override': instance.priceOverride,
      'effective_price': instance.effectivePrice,
      'reason': instance.reason,
    };

AvailabilityCheckRequest _$AvailabilityCheckRequestFromJson(
  Map<String, dynamic> json,
) => AvailabilityCheckRequest(
  checkIn: json['check_in'] as String,
  checkOut: json['check_out'] as String,
);

Map<String, dynamic> _$AvailabilityCheckRequestToJson(
  AvailabilityCheckRequest instance,
) => <String, dynamic>{
  'check_in': instance.checkIn,
  'check_out': instance.checkOut,
};

AvailabilityCheckResponse _$AvailabilityCheckResponseFromJson(
  Map<String, dynamic> json,
) => AvailabilityCheckResponse(
  isAvailable: json['is_available'] as bool,
  checkIn: json['check_in'] as String,
  checkOut: json['check_out'] as String,
  nights: (json['nights'] as num).toInt(),
  totalPrice: (json['total_price'] as num).toDouble(),
  averagePricePerNight: (json['average_price_per_night'] as num).toDouble(),
  priceBreakdown: (json['price_breakdown'] as List<dynamic>)
      .map((e) => PriceBreakdown.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$AvailabilityCheckResponseToJson(
  AvailabilityCheckResponse instance,
) => <String, dynamic>{
  'is_available': instance.isAvailable,
  'check_in': instance.checkIn,
  'check_out': instance.checkOut,
  'nights': instance.nights,
  'total_price': instance.totalPrice,
  'average_price_per_night': instance.averagePricePerNight,
  'price_breakdown': instance.priceBreakdown,
};

PriceBreakdown _$PriceBreakdownFromJson(Map<String, dynamic> json) =>
    PriceBreakdown(
      date: json['date'] as String,
      price: (json['price'] as num).toDouble(),
    );

Map<String, dynamic> _$PriceBreakdownToJson(PriceBreakdown instance) =>
    <String, dynamic>{'date': instance.date, 'price': instance.price};

CalendarUpdateRequest _$CalendarUpdateRequestFromJson(
  Map<String, dynamic> json,
) => CalendarUpdateRequest(
  dates: (json['dates'] as List<dynamic>)
      .map((e) => CalendarUpdateDate.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$CalendarUpdateRequestToJson(
  CalendarUpdateRequest instance,
) => <String, dynamic>{'dates': instance.dates};

CalendarUpdateDate _$CalendarUpdateDateFromJson(Map<String, dynamic> json) =>
    CalendarUpdateDate(
      date: json['date'] as String,
      isAvailable: json['is_available'] as bool,
      priceOverride: (json['price_override'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$CalendarUpdateDateToJson(CalendarUpdateDate instance) =>
    <String, dynamic>{
      'date': instance.date,
      'is_available': instance.isAvailable,
      'price_override': instance.priceOverride,
    };

BlockDatesRequest _$BlockDatesRequestFromJson(Map<String, dynamic> json) =>
    BlockDatesRequest(
      startDate: json['start_date'] as String,
      endDate: json['end_date'] as String,
      reason: json['reason'] as String,
    );

Map<String, dynamic> _$BlockDatesRequestToJson(BlockDatesRequest instance) =>
    <String, dynamic>{
      'start_date': instance.startDate,
      'end_date': instance.endDate,
      'reason': instance.reason,
    };
