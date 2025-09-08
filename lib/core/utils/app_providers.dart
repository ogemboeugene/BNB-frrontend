import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/bnb/presentation/providers/bnb_provider.dart';
import '../../features/bnb/presentation/providers/simple_bnb_provider.dart';
import '../../features/maps/presentation/providers/map_provider.dart';
import '../../features/reviews/presentation/providers/review_provider.dart';
import '../../features/support/presentation/providers/support_ticket_provider.dart';
import '../../features/analytics/providers/analytics_provider.dart';
import '../../features/analytics/data/services/analytics_service.dart';
import '../../features/calendar/providers/calendar_provider.dart';
import '../../features/calendar/data/services/calendar_service.dart';
import '../../features/booking/providers/booking_provider.dart';
import '../../features/preferences/providers/user_preferences_provider.dart';
import '../../features/search/providers/search_provider.dart';
import '../../features/profile/presentation/providers/profile_provider.dart';
import '../../features/profile/data/services/profile_service.dart';
import '../../features/notifications/presentation/providers/notification_provider.dart';

/// Multi-provider setup for the entire app
class AppProviders extends StatelessWidget {
  final Widget child;

  const AppProviders({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Authentication Provider
        ChangeNotifierProvider(
          create: (_) => AuthProvider(),
          lazy: false, // Initialize immediately
        ),
        
        // BNB Provider
        ChangeNotifierProvider(
          create: (_) => BnbProvider(),
        ),
        
        // Simple BNB Provider (for API-aligned operations)
        ChangeNotifierProvider(
          create: (_) => SimpleBnbProvider(),
        ),
        
        // Map Provider
        ChangeNotifierProvider(
          create: (_) => MapProvider(),
        ),
        
        // Review Provider
        ChangeNotifierProvider(
          create: (_) => ReviewProvider(),
        ),
        
        // Support Ticket Provider
        ChangeNotifierProvider<SupportTicketProvider>(
          create: (context) => SupportTicketProvider(),
        ),
        
        // Analytics Provider
        ChangeNotifierProvider<AnalyticsProvider>(
          create: (context) => AnalyticsProvider(
            analyticsService: AnalyticsService.instance,
          ),
        ),
        
        // Calendar Provider
        ChangeNotifierProvider<CalendarProvider>(
          create: (context) => CalendarProvider(
            calendarService: CalendarService.instance,
          ),
        ),
        
        // Booking Provider
        ChangeNotifierProvider(
          create: (context) => BookingProvider(),
        ),
        
        // User Preferences Provider
        ChangeNotifierProvider(
          create: (context) => UserPreferencesProvider(),
        ),
        
        // Search Provider
        ChangeNotifierProvider(
          create: (context) => SearchProvider(),
        ),
        
        // Profile Provider
        ChangeNotifierProvider(
          create: (_) => ProfileProvider(ProfileService()),
        ),
        
        // Notifications Provider  
        ChangeNotifierProvider(
          create: (_) => NotificationProvider(),
        ),
      ],
      child: child,
    );
  }
}

/// Extension to easily access providers from context
extension ProviderExtensions on BuildContext {
  // Auth Provider
  AuthProvider get authProvider => read<AuthProvider>();
  AuthProvider get authProviderWatch => watch<AuthProvider>();
  
  // BNB Provider
  BnbProvider get bnbProvider => read<BnbProvider>();
  BnbProvider get bnbProviderWatch => watch<BnbProvider>();
  
  // Simple BNB Provider
  SimpleBnbProvider get simpleBnbProvider => read<SimpleBnbProvider>();
  SimpleBnbProvider get simpleBnbProviderWatch => watch<SimpleBnbProvider>();
  
  // Map Provider
  MapProvider get mapProvider => read<MapProvider>();
  MapProvider get mapProviderWatch => watch<MapProvider>();
  
  // Review Provider
  ReviewProvider get reviewProvider => read<ReviewProvider>();
  ReviewProvider get reviewProviderWatch => watch<ReviewProvider>();
  
  // Support Ticket Provider
  SupportTicketProvider get supportProvider => read<SupportTicketProvider>();
  SupportTicketProvider get supportProviderWatch => watch<SupportTicketProvider>();
  
  // Analytics Provider
  AnalyticsProvider get analyticsProvider => read<AnalyticsProvider>();
  AnalyticsProvider get analyticsProviderWatch => watch<AnalyticsProvider>();
  
  // Calendar Provider
  CalendarProvider get calendarProvider => read<CalendarProvider>();
  CalendarProvider get calendarProviderWatch => watch<CalendarProvider>();
  
  // Booking Provider
  BookingProvider get bookingProvider => read<BookingProvider>();
  BookingProvider get bookingProviderWatch => watch<BookingProvider>();
  
  // User Preferences Provider
  UserPreferencesProvider get preferencesProvider => read<UserPreferencesProvider>();
  UserPreferencesProvider get preferencesProviderWatch => watch<UserPreferencesProvider>();
  
  // Search Provider
  SearchProvider get searchProvider => read<SearchProvider>();
  SearchProvider get searchProviderWatch => watch<SearchProvider>();
  
  // Convenience methods for common auth operations
  bool get isAuthenticated => watch<AuthProvider>().isAuthenticated;
  bool get isAuthLoading => watch<AuthProvider>().isLoading;
  String? get authError => watch<AuthProvider>().errorMessage;
  
  // User info
  String get userName => watch<AuthProvider>().userDisplayName;
  String get userInitials => watch<AuthProvider>().userInitials;
  String get userRole => watch<AuthProvider>().userRole;
  bool get isAdmin => watch<AuthProvider>().isAdmin;
  bool get isCaretaker => watch<AuthProvider>().isCaretaker;
  bool get isTenant => watch<AuthProvider>().isTenant;
  bool get hasElevatedPrivileges => watch<AuthProvider>().hasElevatedPrivileges;
}
