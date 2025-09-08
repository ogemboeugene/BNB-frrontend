import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/bnb/presentation/screens/bnb_list_screen.dart';
import '../../features/bnb/presentation/screens/add_bnb_screen.dart';
import '../../features/maps/presentation/screens/map_screen.dart';
import '../../features/reviews/presentation/screens/review_screen.dart';
import '../../features/support/presentation/screens/support_tickets_screen.dart';
import '../../features/analytics/presentation/screens/analytics_dashboard_screen.dart';
import '../../features/calendar/presentation/screens/calendar_screen.dart';
import '../../features/booking/screens/bookings_screen.dart';
import '../../features/preferences/screens/user_preferences_screen.dart';
import '../../features/search/presentation/screens/advanced_search_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/bnb/data/models/bnb.dart';
// import '../../features/profile/presentation/screens/profile_screen.dart';
// import '../../features/bills/presentation/screens/bills_screen.dart';
// import '../../features/complaints/presentation/screens/complaints_screen.dart';
// import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../widgets/main_navigation.dart';
import '../utils/auth_guard.dart';

/// Application router configuration using GoRouter
class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    routes: [
      // Splash and Auth Routes
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // Main App Shell with Bottom Navigation
      ShellRoute(
        builder: (context, state, child) {
          return MainNavigation(child: child);
        },
        routes: [
          // Home
          GoRoute(
            path: '/',
            redirect: (context, state) => '/home',
          ),
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),

          // BNB Management
          GoRoute(
            path: '/bnbs',
            builder: (context, state) => const BnbListScreen(),
          ),
          GoRoute(
            path: '/add-bnb',
            builder: (context, state) => const AddBnbScreen(),
          ),

          // Map View
          GoRoute(
            path: '/map',
            builder: (context, state) => const MapScreen(),
          ),

          // Support Tickets
          GoRoute(
            path: '/support',
            builder: (context, state) => const SupportTicketsScreen(),
          ),

          // Analytics Dashboard
          GoRoute(
            path: '/analytics',
            builder: (context, state) => const AnalyticsDashboardScreen(),
          ),

          // Calendar Management
          GoRoute(
            path: '/calendar/:bnbId',
            builder: (context, state) {
              final bnbId = int.parse(state.pathParameters['bnbId']!);
              final bnbName = state.uri.queryParameters['name'];
              return CalendarScreen(
                bnbId: bnbId,
                bnbName: bnbName,
              );
            },
          ),

          // Bookings Management
          GoRoute(
            path: '/bookings',
            builder: (context, state) => const BookingsScreen(),
          ),

          // User Preferences/Settings
          GoRoute(
            path: '/settings',
            builder: (context, state) => const UserPreferencesScreen(),
          ),

          // Advanced Search
          GoRoute(
            path: '/advanced-search',
            builder: (context, state) {
              final queryParams = state.uri.queryParameters;
              final initialQuery = queryParams['query'];
              return AdvancedSearchScreen(
                initialQuery: initialQuery,
              );
            },
          ),

          // Profile
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),

          // Bills
          // GoRoute(
          //   path: '/bills',
          //   builder: (context, state) => const BillsScreen(),
          // ),

          // Complaints
          // GoRoute(
          //   path: '/complaints',
          //   builder: (context, state) => const ComplaintsScreen(),
          // ),

          // Notifications
          GoRoute(
            path: '/notifications',
            builder: (context, state) => const NotificationsScreen(),
          ),
        ],
      ),

      // Detail Routes (outside main shell)
      GoRoute(
        path: '/bnb/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return BnbDetailScreen(bnbId: id);
        },
      ),
      GoRoute(
        path: '/bnb/:id/reviews',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          final bnbData = state.extra as Map<String, dynamic>?;
          final bnb = bnbData?['bnb'] as Bnb?;
          final canAddReview = bnbData?['canAddReview'] as bool? ?? false;
          
          // If no BNB data provided, create a minimal BNB object
          final targetBnb = bnb ?? Bnb(
            id: id,
            name: 'Property #$id',
            description: '',
            address: '',
            city: '',
            state: '',
            country: '',
            postalCode: '',
            latitude: 0.0,
            longitude: 0.0,
            maxGuests: 1,
            bedrooms: 1,
            bathrooms: 1,
            pricePerNight: 0.0,
            checkInTime: '15:00',
            checkOutTime: '11:00',
          );
          
          return ReviewScreen(
            bnb: targetBnb,
            canAddReview: canAddReview,
          );
        },
      ),
      GoRoute(
        path: '/edit-bnb/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return EditBnbScreen(bnbId: id);
        },
      ),
      GoRoute(
        path: '/bill/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return BillDetailScreen(billId: id);
        },
      ),
      GoRoute(
        path: '/complaint/:id',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return ComplaintDetailScreen(complaintId: id);
        },
      ),
    ],
    redirect: (context, state) {
      // Handle authentication redirects
      return AuthGuard.handleRedirect(context, state);
    },
    errorBuilder: (context, state) => ErrorScreen(error: state.error),
  );
}

/// Splash screen for app initialization
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Initialize app services, check auth, etc.
    await Future.delayed(const Duration(seconds: 2));
    
    if (!mounted) return;
    
    // Check if user is authenticated
    final isAuthenticated = await AuthGuard.isAuthenticated();
    
    if (mounted) {
      if (isAuthenticated) {
        context.go('/home');
      } else {
        context.go('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.home_work,
                size: 80,
                color: Colors.white,
              ),
              SizedBox(height: 24),
              Text(
                'WillingHost',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Your BNB Management System',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
              SizedBox(height: 48),
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Error screen for routing errors
class ErrorScreen extends StatelessWidget {
  final Exception? error;

  const ErrorScreen({super.key, this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'Oops! Something went wrong',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error?.toString() ?? 'Unknown error occurred',
              style: const TextStyle(
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  }
}

// Placeholder screens for detail views
class BnbDetailScreen extends StatelessWidget {
  final int bnbId;
  const BnbDetailScreen({super.key, required this.bnbId});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('BNB Details #$bnbId')),
      body: Center(child: Text('BNB Detail Screen for ID: $bnbId')),
    );
  }
}

class EditBnbScreen extends StatelessWidget {
  final int bnbId;
  const EditBnbScreen({super.key, required this.bnbId});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Edit BNB #$bnbId')),
      body: Center(child: Text('Edit BNB Screen for ID: $bnbId')),
    );
  }
}

class BillDetailScreen extends StatelessWidget {
  final int billId;
  const BillDetailScreen({super.key, required this.billId});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Bill Details #$billId')),
      body: Center(child: Text('Bill Detail Screen for ID: $billId')),
    );
  }
}

class ComplaintDetailScreen extends StatelessWidget {
  final int complaintId;
  const ComplaintDetailScreen({super.key, required this.complaintId});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Complaint #$complaintId')),
      body: Center(child: Text('Complaint Detail Screen for ID: $complaintId')),
    );
  }
}
