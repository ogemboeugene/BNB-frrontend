/// App-wide constants for WillingHost BNB Management System
class AppConstants {
  // API Configuration
  static const String baseUrl = 'https://cm31hz80-8000.uks1.devtunnels.ms/api/v1';
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String logoutEndpoint = '/auth/logout';
  static const String refreshEndpoint = '/auth/refresh';
  static const String bnbsEndpoint = '/bnbs';
  static const String billsEndpoint = '/bills';
  static const String complaintsEndpoint = '/complaints';
  static const String profileEndpoint = '/profile';
  static const String notificationsEndpoint = '/notifications';

  // Cloudinary Configuration
  static const String cloudinaryCloudName = 'your-cloudinary-cloud-name';
  static const String cloudinaryUploadPreset = 'your-upload-preset';
  static const String cloudinaryBaseUrl = 'https://api.cloudinary.com/v1_1';

  // SharedPreferences Keys
  static const String authTokenKey = 'auth_token';
  static const String userDataKey = 'user_data';
  static const String rememberMeKey = 'remember_me';
  static const String lastLoginKey = 'last_login';

  // App Configuration
  static const String appName = 'WillingHost BNB';
  static const String appVersion = '1.0.0';
  static const int requestTimeoutSeconds = 30;
  static const int paginationLimit = 20;

  // User Roles
  static const String roleTenant = 'tenant';
  static const String roleCaretaker = 'caretaker';
  static const String roleAdmin = 'admin';

  // Error Messages
  static const String networkErrorMessage = 'Network connection failed. Please check your internet connection.';
  static const String serverErrorMessage = 'Server error occurred. Please try again later.';
  static const String unauthorizedMessage = 'Session expired. Please login again.';
  static const String validationErrorMessage = 'Please check your input and try again.';
  static const String genericErrorMessage = 'Something went wrong. Please try again.';

  // Success Messages
  static const String loginSuccessMessage = 'Welcome back!';
  static const String registerSuccessMessage = 'Account created successfully!';
  static const String updateSuccessMessage = 'Updated successfully!';
  static const String deleteSuccessMessage = 'Deleted successfully!';
  static const String uploadSuccessMessage = 'Upload completed!';

  // Animation Durations
  static const int shortAnimationDuration = 200;
  static const int mediumAnimationDuration = 300;
  static const int longAnimationDuration = 500;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double cardBorderRadius = 12.0;
  static const double buttonBorderRadius = 8.0;
  static const double defaultElevation = 4.0;

  // Image Constants
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const List<String> allowedImageFormats = ['jpg', 'jpeg', 'png', 'webp'];
}

/// Organized API endpoints
class ApiEndpoints {
  static const String baseUrl = 'https://cm31hz80-8000.uks1.devtunnels.ms/api/v1';
  
  // Authentication endpoints
  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';
  static const String logout = '$baseUrl/auth/logout';
  static const String refreshToken = '$baseUrl/auth/refresh';
  static const String profile = '$baseUrl/auth/profile';
  static const String updateProfile = '$baseUrl/auth/profile';
  static const String changePassword = '$baseUrl/auth/change-password';
  static const String forgotPassword = '$baseUrl/auth/forgot-password';
  static const String resetPassword = '$baseUrl/auth/reset-password';
  
  // BNB endpoints
  static const String bnbs = '$baseUrl/bnbs';
  static const String featuredBnbs = '$baseUrl/bnbs/featured';
  static const String myBnbs = '$baseUrl/bnbs/my-bnbs';
  static const String managedBnbs = '$baseUrl/bnbs/managed-bnbs';
  static const String searchBnbs = '$baseUrl/bnbs/search';
  static const String nearbyBnbs = '$baseUrl/bnbs/nearby';
  
  // Bills endpoints
  static const String bills = '$baseUrl/bills';
  static const String myBills = '$baseUrl/bills/my-bills';
  
  // Complaints endpoints
  static const String complaints = '$baseUrl/complaints';
  static const String myComplaints = '$baseUrl/complaints/my-complaints';
  
  // Notifications endpoints
  static const String notifications = '$baseUrl/notifications';
  static const String markAsRead = '$baseUrl/notifications/mark-as-read';
}
