// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'support_ticket.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SupportTicket _$SupportTicketFromJson(Map<String, dynamic> json) =>
    SupportTicket(
      id: (json['id'] as num?)?.toInt(),
      ticketNumber: json['ticket_number'] as String,
      subject: json['subject'] as String,
      message: json['message'] as String,
      status:
          $enumDecodeNullable(_$TicketStatusEnumMap, json['status']) ??
          TicketStatus.open,
      priority:
          $enumDecodeNullable(_$TicketPriorityEnumMap, json['priority']) ??
          TicketPriority.medium,
      category:
          $enumDecodeNullable(_$TicketCategoryEnumMap, json['category']) ??
          TicketCategory.general,
      attachments: (json['attachments'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      resolvedAt: json['resolved_at'] == null
          ? null
          : DateTime.parse(json['resolved_at'] as String),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      user: json['user'] == null
          ? null
          : TicketUser.fromJson(json['user'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SupportTicketToJson(SupportTicket instance) =>
    <String, dynamic>{
      'id': instance.id,
      'ticket_number': instance.ticketNumber,
      'subject': instance.subject,
      'message': instance.message,
      'status': _$TicketStatusEnumMap[instance.status]!,
      'priority': _$TicketPriorityEnumMap[instance.priority]!,
      'category': _$TicketCategoryEnumMap[instance.category]!,
      'attachments': instance.attachments,
      'resolved_at': instance.resolvedAt?.toIso8601String(),
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'user': instance.user,
    };

const _$TicketStatusEnumMap = {
  TicketStatus.open: 'open',
  TicketStatus.inProgress: 'in_progress',
  TicketStatus.resolved: 'resolved',
  TicketStatus.closed: 'closed',
};

const _$TicketPriorityEnumMap = {
  TicketPriority.low: 'low',
  TicketPriority.medium: 'medium',
  TicketPriority.high: 'high',
  TicketPriority.urgent: 'urgent',
};

const _$TicketCategoryEnumMap = {
  TicketCategory.technical: 'technical',
  TicketCategory.billing: 'billing',
  TicketCategory.general: 'general',
  TicketCategory.booking: 'booking',
  TicketCategory.account: 'account',
};

TicketUser _$TicketUserFromJson(Map<String, dynamic> json) => TicketUser(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  email: json['email'] as String?,
  avatar: json['avatar'] as String?,
);

Map<String, dynamic> _$TicketUserToJson(TicketUser instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'avatar': instance.avatar,
    };

SupportTicketRequest _$SupportTicketRequestFromJson(
  Map<String, dynamic> json,
) => SupportTicketRequest(
  subject: json['subject'] as String,
  message: json['message'] as String,
  priority:
      $enumDecodeNullable(_$TicketPriorityEnumMap, json['priority']) ??
      TicketPriority.medium,
  category:
      $enumDecodeNullable(_$TicketCategoryEnumMap, json['category']) ??
      TicketCategory.general,
  attachments: (json['attachments'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$SupportTicketRequestToJson(
  SupportTicketRequest instance,
) => <String, dynamic>{
  'subject': instance.subject,
  'message': instance.message,
  'priority': _$TicketPriorityEnumMap[instance.priority]!,
  'category': _$TicketCategoryEnumMap[instance.category]!,
  'attachments': instance.attachments,
};

SupportTicketUpdateRequest _$SupportTicketUpdateRequestFromJson(
  Map<String, dynamic> json,
) => SupportTicketUpdateRequest(
  message: json['message'] as String?,
  priority: $enumDecodeNullable(_$TicketPriorityEnumMap, json['priority']),
  status: $enumDecodeNullable(_$TicketStatusEnumMap, json['status']),
);

Map<String, dynamic> _$SupportTicketUpdateRequestToJson(
  SupportTicketUpdateRequest instance,
) => <String, dynamic>{
  'message': instance.message,
  'priority': _$TicketPriorityEnumMap[instance.priority],
  'status': _$TicketStatusEnumMap[instance.status],
};

SupportTicketListResponse _$SupportTicketListResponseFromJson(
  Map<String, dynamic> json,
) => SupportTicketListResponse(
  data: (json['data'] as List<dynamic>)
      .map((e) => SupportTicket.fromJson(e as Map<String, dynamic>))
      .toList(),
  meta: TicketMeta.fromJson(json['meta'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SupportTicketListResponseToJson(
  SupportTicketListResponse instance,
) => <String, dynamic>{'data': instance.data, 'meta': instance.meta};

TicketMeta _$TicketMetaFromJson(Map<String, dynamic> json) => TicketMeta(
  currentPage: (json['current_page'] as num).toInt(),
  lastPage: (json['last_page'] as num).toInt(),
  perPage: (json['per_page'] as num).toInt(),
  total: (json['total'] as num).toInt(),
);

Map<String, dynamic> _$TicketMetaToJson(TicketMeta instance) =>
    <String, dynamic>{
      'current_page': instance.currentPage,
      'last_page': instance.lastPage,
      'per_page': instance.perPage,
      'total': instance.total,
    };
