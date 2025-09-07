import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/bnb/presentation/providers/bnb_provider.dart';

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
        
        // Profile Provider
        // ChangeNotifierProvider(
        //   create: (_) => ProfileProvider(),
        // ),
        
        // Bills Provider
        // ChangeNotifierProvider(
        //   create: (_) => BillsProvider(),
        // ),
        
        // Complaints Provider
        // ChangeNotifierProvider(
        //   create: (_) => ComplaintsProvider(),
        // ),
        
        // Notifications Provider
        // ChangeNotifierProvider(
        //   create: (_) => NotificationsProvider(),
        // ),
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
