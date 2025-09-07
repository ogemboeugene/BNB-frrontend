import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Authentication guard for route protection
class AuthGuard {
  /// Check if user is authenticated
  static Future<bool> isAuthenticated() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      return token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Handle route redirects based on authentication status
  static Future<String?> handleRedirect(BuildContext context, GoRouterState state) async {
    final isAuth = await isAuthenticated();
    final currentPath = state.uri.path;
    final isLoginRoute = currentPath == '/login' || currentPath == '/register';
    final isSplashRoute = currentPath == '/splash';

    // Allow splash screen
    if (isSplashRoute) {
      return null;
    }

    // If not authenticated and not on login/register, redirect to login
    if (!isAuth && !isLoginRoute) {
      return '/login';
    }

    // If authenticated and on login/register, redirect to home
    if (isAuth && isLoginRoute) {
      return '/home';
    }

    // No redirect needed
    return null;
  }

  /// Get user role for role-based access
  static Future<String?> getUserRole() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('user_role');
    } catch (e) {
      return null;
    }
  }

  /// Check if user has elevated privileges (owner/caretaker)
  static Future<bool> hasElevatedPrivileges() async {
    final role = await getUserRole();
    return role == 'owner' || role == 'caretaker' || role == 'admin';
  }

  /// Logout user and clear authentication data
  static Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      await prefs.remove('user_role');
      await prefs.remove('user_data');
    } catch (e) {
      // Handle error silently
    }
  }
}
