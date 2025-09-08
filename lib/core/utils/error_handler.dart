import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Global error handler for the WillingHost app
class GlobalErrorHandler {
  static final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey = 
      GlobalKey<ScaffoldMessengerState>();

  static GlobalKey<ScaffoldMessengerState> get scaffoldMessengerKey => 
      _scaffoldMessengerKey;

  /// Show error snackbar
  static void showError(String message, {Duration? duration}) {
    _scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.error,
        duration: duration ?? const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  /// Show success snackbar
  static void showSuccess(String message, {Duration? duration}) {
    _scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.success,
        duration: duration ?? const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  /// Show warning snackbar
  static void showWarning(String message, {Duration? duration}) {
    _scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.warning_outlined,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.warning,
        duration: duration ?? const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  /// Show info snackbar
  static void showInfo(String message, {Duration? duration}) {
    _scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.info_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        duration: duration ?? const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  /// Show action snackbar with retry/undo capability
  static void showActionError(
    String message, {
    required String actionLabel,
    required VoidCallback onAction,
    Duration? duration,
  }) {
    _scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: AppColors.error,
        duration: duration ?? const Duration(seconds: 6),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.all(16),
        action: SnackBarAction(
          label: actionLabel,
          textColor: Colors.white,
          onPressed: onAction,
        ),
      ),
    );
  }

  /// Handle and display API errors
  static void handleApiError(dynamic error) {
    String message;
    
    if (error is String) {
      message = error;
    } else if (error.toString().contains('SocketException')) {
      message = 'No internet connection. Please check your network.';
    } else if (error.toString().contains('TimeoutException')) {
      message = 'Request timeout. Please try again.';
    } else if (error.toString().contains('FormatException')) {
      message = 'Invalid response from server.';
    } else if (error.toString().contains('401')) {
      message = 'Session expired. Please login again.';
    } else if (error.toString().contains('403')) {
      message = 'Access denied. You don\'t have permission.';
    } else if (error.toString().contains('404')) {
      message = 'Resource not found.';
    } else if (error.toString().contains('500')) {
      message = 'Server error. Please try again later.';
    } else {
      message = 'An unexpected error occurred. Please try again.';
    }
    
    showError(message);
  }

  /// Clear all snackbars
  static void clearAll() {
    _scaffoldMessengerKey.currentState?.clearSnackBars();
  }
}

/// Alias for GlobalErrorHandler for backward compatibility
class ErrorHandler {
  static void showError(String message, {Duration? duration}) =>
      GlobalErrorHandler.showError(message, duration: duration);
  
  static void showSuccess(String message, {Duration? duration}) =>
      GlobalErrorHandler.showSuccess(message, duration: duration);
  
  static void showWarning(String message, {Duration? duration}) =>
      GlobalErrorHandler.showWarning(message, duration: duration);
  
  static void showInfo(String message, {Duration? duration}) =>
      GlobalErrorHandler.showInfo(message, duration: duration);
  
  static void handleApiError(dynamic error) =>
      GlobalErrorHandler.handleApiError(error);
  
  static String getErrorMessage(dynamic error) {
    if (error is String) {
      return error;
    } else if (error.toString().contains('SocketException')) {
      return 'No internet connection. Please check your network.';
    } else if (error.toString().contains('TimeoutException')) {
      return 'Request timeout. Please try again.';
    } else if (error.toString().contains('FormatException')) {
      return 'Invalid response from server.';
    } else if (error.toString().contains('401')) {
      return 'Session expired. Please login again.';
    } else if (error.toString().contains('403')) {
      return 'Access denied. You don\'t have permission.';
    } else if (error.toString().contains('404')) {
      return 'Resource not found.';
    } else if (error.toString().contains('500')) {
      return 'Server error. Please try again later.';
    } else {
      return 'An unexpected error occurred. Please try again.';
    }
  }
}

/// Offline detection and handling
class OfflineHandler {
  static bool _isOffline = false;
  static bool get isOffline => _isOffline;

  static void setOfflineStatus(bool offline) {
    if (_isOffline != offline) {
      _isOffline = offline;
      
      if (offline) {
        GlobalErrorHandler.showWarning(
          'You\'re offline. Some features may not work.',
          duration: const Duration(seconds: 5),
        );
      } else {
        GlobalErrorHandler.showSuccess(
          'Connection restored!',
          duration: const Duration(seconds: 2),
        );
      }
    }
  }

  /// Show offline message with retry option
  static void showOfflineMessage({VoidCallback? onRetry}) {
    GlobalErrorHandler.showActionError(
      'No internet connection available.',
      actionLabel: 'Retry',
      onAction: onRetry ?? () {},
      duration: const Duration(seconds: 8),
    );
  }
}

/// Loading overlay for global loading states
class LoadingOverlay {
  static OverlayEntry? _overlayEntry;
  static bool _isShowing = false;

  static void show(BuildContext context, {String? message}) {
    if (_isShowing) return;

    _overlayEntry = OverlayEntry(
      builder: (context) => Material(
        color: Colors.black54,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
                if (message != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    message,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
    _isShowing = true;
  }

  static void hide() {
    if (_isShowing && _overlayEntry != null) {
      _overlayEntry!.remove();
      _overlayEntry = null;
      _isShowing = false;
    }
  }
}
