import 'package:json_annotation/json_annotation.dart';

part 'review.g.dart';

/// Review model representing a user review for a BNB property
@JsonSerializable()
class Review {
  final int? id;
  final int rating;
  final String comment;
  
  @JsonKey(name: 'stay_date')
  final DateTime stayDate;
  
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
  
  final ReviewUser? user;
  
  @JsonKey(name: 'feedback_categories')
  final List<String>? feedbackCategories;

  const Review({
    this.id,
    required this.rating,
    required this.comment,
    required this.stayDate,
    this.createdAt,
    this.updatedAt,
    this.user,
    this.feedbackCategories,
  });

  factory Review.fromJson(Map<String, dynamic> json) => _$ReviewFromJson(json);
  Map<String, dynamic> toJson() => _$ReviewToJson(this);

  /// Create a copy of this review with updated fields
  Review copyWith({
    int? id,
    int? rating,
    String? comment,
    DateTime? stayDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    ReviewUser? user,
    List<String>? feedbackCategories,
  }) {
    return Review(
      id: id ?? this.id,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      stayDate: stayDate ?? this.stayDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      user: user ?? this.user,
      feedbackCategories: feedbackCategories ?? this.feedbackCategories,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Review && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// User information for review
@JsonSerializable()
class ReviewUser {
  final int id;
  final String name;
  final String? avatar;

  const ReviewUser({
    required this.id,
    required this.name,
    this.avatar,
  });

  factory ReviewUser.fromJson(Map<String, dynamic> json) => _$ReviewUserFromJson(json);
  Map<String, dynamic> toJson() => _$ReviewUserToJson(this);
}

/// Request model for creating a review
@JsonSerializable()
class ReviewRequest {
  final int rating;
  final String comment;
  
  @JsonKey(name: 'stay_date')
  final String stayDate;  // Date in YYYY-MM-DD format
  
  @JsonKey(name: 'feedback_categories')
  final List<String>? feedbackCategories;

  const ReviewRequest({
    required this.rating,
    required this.comment,
    required this.stayDate,
    this.feedbackCategories,
  });

  factory ReviewRequest.fromJson(Map<String, dynamic> json) => _$ReviewRequestFromJson(json);
  Map<String, dynamic> toJson() => _$ReviewRequestToJson(this);

  /// Create ReviewRequest from form data
  factory ReviewRequest.create({
    required int rating,
    required String comment,
    required DateTime stayDate,
    List<String>? feedbackCategories,
  }) {
    return ReviewRequest(
      rating: rating,
      comment: comment,
      stayDate: stayDate.toIso8601String().split('T')[0], // Format as YYYY-MM-DD
      feedbackCategories: feedbackCategories,
    );
  }
}

/// Request model for updating a review
@JsonSerializable()
class ReviewUpdateRequest {
  final int? rating;
  final String? comment;

  const ReviewUpdateRequest({
    this.rating,
    this.comment,
  });

  factory ReviewUpdateRequest.fromJson(Map<String, dynamic> json) => _$ReviewUpdateRequestFromJson(json);
  Map<String, dynamic> toJson() => _$ReviewUpdateRequestToJson(this);
}

/// Review list response with pagination
@JsonSerializable()
class ReviewListResponse {
  final List<Review> data;
  final ReviewMeta meta;

  const ReviewListResponse({
    required this.data,
    required this.meta,
  });

  factory ReviewListResponse.fromJson(Map<String, dynamic> json) => _$ReviewListResponseFromJson(json);
  Map<String, dynamic> toJson() => _$ReviewListResponseToJson(this);
}

/// Review metadata with pagination and BNB info
@JsonSerializable()
class ReviewMeta {
  @JsonKey(name: 'current_page')
  final int currentPage;
  
  @JsonKey(name: 'last_page')
  final int lastPage;
  
  @JsonKey(name: 'per_page')
  final int perPage;
  
  final int total;
  
  @JsonKey(name: 'bnb_info')
  final ReviewBnbInfo? bnbInfo;

  const ReviewMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.bnbInfo,
  });

  factory ReviewMeta.fromJson(Map<String, dynamic> json) => _$ReviewMetaFromJson(json);
  Map<String, dynamic> toJson() => _$ReviewMetaToJson(this);
}

/// BNB information in review metadata
@JsonSerializable()
class ReviewBnbInfo {
  final int id;
  final String name;
  
  @JsonKey(name: 'average_rating')
  final double averageRating;
  
  @JsonKey(name: 'total_reviews')
  final int totalReviews;

  const ReviewBnbInfo({
    required this.id,
    required this.name,
    required this.averageRating,
    required this.totalReviews,
  });

  factory ReviewBnbInfo.fromJson(Map<String, dynamic> json) => _$ReviewBnbInfoFromJson(json);
  Map<String, dynamic> toJson() => _$ReviewBnbInfoToJson(this);
}

/// Review statistics for analytics
@JsonSerializable()
class ReviewStats {
  @JsonKey(name: 'average_rating')
  final double averageRating;
  
  @JsonKey(name: 'total_reviews')
  final int totalReviews;
  
  @JsonKey(name: 'rating_breakdown')
  final Map<String, int> ratingBreakdown;
  
  @JsonKey(name: 'recent_reviews')
  final List<Review> recentReviews;

  const ReviewStats({
    required this.averageRating,
    required this.totalReviews,
    required this.ratingBreakdown,
    required this.recentReviews,
  });

  factory ReviewStats.fromJson(Map<String, dynamic> json) => _$ReviewStatsFromJson(json);
  Map<String, dynamic> toJson() => _$ReviewStatsToJson(this);
}