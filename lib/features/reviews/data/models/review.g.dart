// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'review.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Review _$ReviewFromJson(Map<String, dynamic> json) => Review(
  id: (json['id'] as num?)?.toInt(),
  rating: (json['rating'] as num).toInt(),
  comment: json['comment'] as String,
  stayDate: DateTime.parse(json['stay_date'] as String),
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
  user: json['user'] == null
      ? null
      : ReviewUser.fromJson(json['user'] as Map<String, dynamic>),
  feedbackCategories: (json['feedback_categories'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
);

Map<String, dynamic> _$ReviewToJson(Review instance) => <String, dynamic>{
  'id': instance.id,
  'rating': instance.rating,
  'comment': instance.comment,
  'stay_date': instance.stayDate.toIso8601String(),
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
  'user': instance.user,
  'feedback_categories': instance.feedbackCategories,
};

ReviewUser _$ReviewUserFromJson(Map<String, dynamic> json) => ReviewUser(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  avatar: json['avatar'] as String?,
);

Map<String, dynamic> _$ReviewUserToJson(ReviewUser instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'avatar': instance.avatar,
    };

ReviewRequest _$ReviewRequestFromJson(Map<String, dynamic> json) =>
    ReviewRequest(
      rating: (json['rating'] as num).toInt(),
      comment: json['comment'] as String,
      stayDate: json['stay_date'] as String,
      feedbackCategories: (json['feedback_categories'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$ReviewRequestToJson(ReviewRequest instance) =>
    <String, dynamic>{
      'rating': instance.rating,
      'comment': instance.comment,
      'stay_date': instance.stayDate,
      'feedback_categories': instance.feedbackCategories,
    };

ReviewUpdateRequest _$ReviewUpdateRequestFromJson(Map<String, dynamic> json) =>
    ReviewUpdateRequest(
      rating: (json['rating'] as num?)?.toInt(),
      comment: json['comment'] as String?,
    );

Map<String, dynamic> _$ReviewUpdateRequestToJson(
  ReviewUpdateRequest instance,
) => <String, dynamic>{'rating': instance.rating, 'comment': instance.comment};

ReviewListResponse _$ReviewListResponseFromJson(Map<String, dynamic> json) =>
    ReviewListResponse(
      data: (json['data'] as List<dynamic>)
          .map((e) => Review.fromJson(e as Map<String, dynamic>))
          .toList(),
      meta: ReviewMeta.fromJson(json['meta'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ReviewListResponseToJson(ReviewListResponse instance) =>
    <String, dynamic>{'data': instance.data, 'meta': instance.meta};

ReviewMeta _$ReviewMetaFromJson(Map<String, dynamic> json) => ReviewMeta(
  currentPage: (json['current_page'] as num).toInt(),
  lastPage: (json['last_page'] as num).toInt(),
  perPage: (json['per_page'] as num).toInt(),
  total: (json['total'] as num).toInt(),
  bnbInfo: json['bnb_info'] == null
      ? null
      : ReviewBnbInfo.fromJson(json['bnb_info'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ReviewMetaToJson(ReviewMeta instance) =>
    <String, dynamic>{
      'current_page': instance.currentPage,
      'last_page': instance.lastPage,
      'per_page': instance.perPage,
      'total': instance.total,
      'bnb_info': instance.bnbInfo,
    };

ReviewBnbInfo _$ReviewBnbInfoFromJson(Map<String, dynamic> json) =>
    ReviewBnbInfo(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      averageRating: (json['average_rating'] as num).toDouble(),
      totalReviews: (json['total_reviews'] as num).toInt(),
    );

Map<String, dynamic> _$ReviewBnbInfoToJson(ReviewBnbInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'average_rating': instance.averageRating,
      'total_reviews': instance.totalReviews,
    };

ReviewStats _$ReviewStatsFromJson(Map<String, dynamic> json) => ReviewStats(
  averageRating: (json['average_rating'] as num).toDouble(),
  totalReviews: (json['total_reviews'] as num).toInt(),
  ratingBreakdown: Map<String, int>.from(json['rating_breakdown'] as Map),
  recentReviews: (json['recent_reviews'] as List<dynamic>)
      .map((e) => Review.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ReviewStatsToJson(ReviewStats instance) =>
    <String, dynamic>{
      'average_rating': instance.averageRating,
      'total_reviews': instance.totalReviews,
      'rating_breakdown': instance.ratingBreakdown,
      'recent_reviews': instance.recentReviews,
    };
