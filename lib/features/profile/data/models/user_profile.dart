/// User profile model for WillingHost BNB Management System
class UserProfile {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final String? avatar;
  final String? address;
  final String? bio;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ProfileStats? stats;

  const UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    this.avatar,
    this.address,
    this.bio,
    required this.createdAt,
    required this.updatedAt,
    this.stats,
  });

  String get fullName => '$firstName $lastName';
  String get initials => '${firstName[0]}${lastName[0]}'.toUpperCase();

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as int,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      avatar: json['avatar'] as String?,
      address: json['address'] as String?,
      bio: json['bio'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      stats: json['stats'] != null 
          ? ProfileStats.fromJson(json['stats'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'address': address,
      'bio': bio,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'stats': stats?.toJson(),
    };
  }

  UserProfile copyWith({
    int? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? avatar,
    String? address,
    String? bio,
    DateTime? createdAt,
    DateTime? updatedAt,
    ProfileStats? stats,
  }) {
    return UserProfile(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      address: address ?? this.address,
      bio: bio ?? this.bio,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      stats: stats ?? this.stats,
    );
  }
}

/// Profile statistics model
class ProfileStats {
  final int totalBnbs;
  final int activeBnbs;
  final int totalBookings;
  final int totalReviews;
  final double averageRating;
  final double totalEarnings;

  const ProfileStats({
    required this.totalBnbs,
    required this.activeBnbs,
    required this.totalBookings,
    required this.totalReviews,
    required this.averageRating,
    required this.totalEarnings,
  });

  factory ProfileStats.fromJson(Map<String, dynamic> json) {
    return ProfileStats(
      totalBnbs: json['total_bnbs'] as int,
      activeBnbs: json['active_bnbs'] as int,
      totalBookings: json['total_bookings'] as int,
      totalReviews: json['total_reviews'] as int,
      averageRating: (json['average_rating'] as num).toDouble(),
      totalEarnings: (json['total_earnings'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_bnbs': totalBnbs,
      'active_bnbs': activeBnbs,
      'total_bookings': totalBookings,
      'total_reviews': totalReviews,
      'average_rating': averageRating,
      'total_earnings': totalEarnings,
    };
  }
}
