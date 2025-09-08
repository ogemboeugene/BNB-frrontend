import 'dart:convert';

/// User model representing authenticated user data
class User {
  final int id;
  final String name;
  final String email;
  final String role;
  final String? profileImageUrl;
  final DateTime? emailVerifiedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.profileImageUrl,
    this.emailVerifiedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create User from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    // Handle role - it can be either a string or an object
    String userRole;
    if (json['role'] is String) {
      userRole = json['role'] as String;
    } else if (json['role'] is Map<String, dynamic>) {
      userRole = json['role']['name'] as String? ?? 'user';
    } else {
      userRole = 'user';
    }

    // Handle account information
    Map<String, dynamic>? account = json['account'] as Map<String, dynamic>?;
    
    return User(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      role: userRole,
      profileImageUrl: json['profile_image_url'] as String?,
      emailVerifiedAt: account?['email_verified_at'] != null
          ? DateTime.parse(account!['email_verified_at'] as String)
          : (json['email_verified_at'] != null
              ? DateTime.parse(json['email_verified_at'] as String)
              : null),
      createdAt: DateTime.parse(
        (account?['created_at'] ?? json['created_at']) as String
      ),
      updatedAt: DateTime.parse(
        (account?['updated_at'] ?? json['updated_at']) as String
      ),
    );
  }

  /// Convert User to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'profile_image_url': profileImageUrl,
      'email_verified_at': emailVerifiedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Convert User to JSON string
  String toJsonString() {
    return json.encode(toJson());
  }

  /// Create User from JSON string
  factory User.fromJsonString(String jsonString) {
    final Map<String, dynamic> json = jsonDecode(jsonString);
    return User.fromJson(json);
  }

  /// Check if user is admin
  bool get isAdmin => role.toLowerCase() == 'admin';

  /// Check if user is caretaker
  bool get isCaretaker => role.toLowerCase() == 'caretaker';

  /// Check if user is tenant
  bool get isTenant => role.toLowerCase() == 'tenant';

  /// Check if user has admin or caretaker privileges
  bool get hasElevatedPrivileges => isAdmin || isCaretaker;

  /// Get display name (first name only)
  String get displayName {
    final parts = name.split(' ');
    return parts.isNotEmpty ? parts.first : name;
  }

  /// Get initials for avatar
  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    } else if (parts.isNotEmpty) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return 'U';
  }

  /// Check if email is verified
  bool get isEmailVerified => emailVerifiedAt != null;

  /// Get formatted role for display
  String get formattedRole {
    switch (role.toLowerCase()) {
      case 'admin':
        return 'Administrator';
      case 'caretaker':
        return 'Caretaker';
      case 'tenant':
        return 'Tenant';
      default:
        return role;
    }
  }

  /// Create a copy of User with updated fields
  User copyWith({
    int? id,
    String? name,
    String? email,
    String? role,
    String? profileImageUrl,
    DateTime? emailVerifiedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      emailVerifiedAt: emailVerifiedAt ?? this.emailVerifiedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id && other.email == email;
  }

  @override
  int get hashCode => id.hashCode ^ email.hashCode;

  @override
  String toString() {
    return 'User(id: $id, name: $name, email: $email, role: $role)';
  }
}

/// Authentication request models
class LoginRequest {
  final String email;
  final String password;
  final bool rememberMe;

  const LoginRequest({
    required this.email,
    required this.password,
    this.rememberMe = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'remember_me': rememberMe,
    };
  }
}

class RegisterRequest {
  final String name;
  final String email;
  final String password;
  final String passwordConfirmation;
  final String role;

  const RegisterRequest({
    required this.name,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
    this.role = 'tenant', // Default role
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
      'role': role,
    };
  }
}

class UpdateProfileRequest {
  final String? name;
  final String? email;
  final String? profileImageUrl;

  const UpdateProfileRequest({
    this.name,
    this.email,
    this.profileImageUrl,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (email != null) data['email'] = email;
    if (profileImageUrl != null) data['profile_image_url'] = profileImageUrl;
    return data;
  }
}

class ChangePasswordRequest {
  final String currentPassword;
  final String newPassword;
  final String newPasswordConfirmation;

  const ChangePasswordRequest({
    required this.currentPassword,
    required this.newPassword,
    required this.newPasswordConfirmation,
  });

  Map<String, dynamic> toJson() {
    return {
      'current_password': currentPassword,
      'new_password': newPassword,
      'new_password_confirmation': newPasswordConfirmation,
    };
  }
}

/// Authentication response models
class AuthResponse {
  final User user;
  final String token;
  final String tokenType;
  final DateTime? expiresAt;

  const AuthResponse({
    required this.user,
    required this.token,
    this.tokenType = 'Bearer',
    this.expiresAt,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      user: User.fromJson(json['user'] as Map<String, dynamic>),
      token: json['token'] as String,
      tokenType: json['token_type'] as String? ?? 'Bearer',
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'token': token,
      'token_type': tokenType,
      'expires_at': expiresAt?.toIso8601String(),
    };
  }

  /// Check if token is expired
  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  /// Get authorization header value
  String get authorizationHeader => '$tokenType $token';
}
