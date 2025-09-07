import 'package:flutter/material.dart';
import 'custom_button.dart';

/// Generic error screen for app-wide error handling
class ErrorScreen extends StatelessWidget {
  final String? title;
  final String? message;
  final String? actionText;
  final VoidCallback? onAction;
  final IconData? icon;

  const ErrorScreen({
    super.key,
    this.title,
    this.message,
    this.actionText,
    this.onAction,
    this.icon,
  });

  /// Network error screen
  factory ErrorScreen.network({VoidCallback? onRetry}) {
    return ErrorScreen(
      title: 'No Internet Connection',
      message: 'Please check your internet connection and try again.',
      actionText: onRetry != null ? 'Retry' : null,
      onAction: onRetry,
      icon: Icons.wifi_off,
    );
  }

  /// Server error screen
  factory ErrorScreen.server({VoidCallback? onRetry}) {
    return ErrorScreen(
      title: 'Server Error',
      message: 'Something went wrong on our end. Please try again later.',
      actionText: onRetry != null ? 'Retry' : null,
      onAction: onRetry,
      icon: Icons.error,
    );
  }

  /// Not found error screen
  factory ErrorScreen.notFound({VoidCallback? onGoHome}) {
    return ErrorScreen(
      title: 'Page Not Found',
      message: 'The page you are looking for does not exist.',
      actionText: onGoHome != null ? 'Go Home' : null,
      onAction: onGoHome,
      icon: Icons.search_off,
    );
  }

  /// Unauthorized error screen
  factory ErrorScreen.unauthorized({VoidCallback? onLogin}) {
    return ErrorScreen(
      title: 'Access Denied',
      message: 'You need to login to access this page.',
      actionText: onLogin != null ? 'Login' : null,
      onAction: onLogin,
      icon: Icons.lock,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // Determine icon to display
    final IconData displayIcon = icon ?? Icons.error;
    
    // Determine title to display
    final String displayTitle = title ?? 'Something went wrong';
    
    // Determine message to display
    final String displayMessage = message ?? 'An unexpected error occurred. Please try again.';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              displayIcon,
              size: 64,
              color: theme.colorScheme.error.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 24),
            Text(
              displayTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              displayMessage,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            if (onAction != null && actionText != null)
              CustomButton(
                text: actionText!,
                onPressed: onAction!,
                style: CustomButtonStyle.filled,
                isFullWidth: false,
              ),
          ],
        ),
      ),
    );
  }
}

/// Inline error widget for smaller error displays
class InlineErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const InlineErrorWidget({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.colorScheme.error.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                Icons.error_outline,
                color: theme.colorScheme.error,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            ],
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            CustomButton(
              text: 'Retry',
              onPressed: onRetry!,
              style: CustomButtonStyle.outline,
              isFullWidth: false,
            ),
          ],
        ],
      ),
    );
  }
}

/// Empty state widget for when no data is available
class EmptyStateWidget extends StatelessWidget {
  final String title;
  final String message;
  final IconData? icon;
  final String? actionText;
  final VoidCallback? onAction;

  const EmptyStateWidget({
    super.key,
    required this.title,
    required this.message,
    this.icon,
    this.actionText,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon ?? Icons.inbox,
              size: 64,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            if (onAction != null && actionText != null) ...[
              const SizedBox(height: 32),
              CustomButton(
                text: actionText!,
                onPressed: onAction!,
                style: CustomButtonStyle.filled,
                isFullWidth: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
