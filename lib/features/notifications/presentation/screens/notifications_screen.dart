import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../providers/notification_provider.dart';
import '../widgets/notification_filters.dart';
import '../widgets/notification_list_item.dart';
import '../../data/models/notification_models.dart';

/// Notifications screen displaying user notifications
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<NotificationProvider>();
      provider.loadNotifications(refresh: true);
      provider.loadCount();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.95) {
      context.read<NotificationProvider>().loadNotifications();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
          ),
        ),
        actions: [
          Consumer<NotificationProvider>(
            builder: (context, provider, child) {
              if (provider.unreadCount > 0) {
                return TextButton(
                  onPressed: () async {
                    if (!mounted) return;
                    final scaffoldMessenger = ScaffoldMessenger.of(context);
                    await provider.markAllAsRead();
                    if (mounted) {
                      scaffoldMessenger.showSnackBar(
                        const SnackBar(
                          content: Text('All notifications marked as read'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    }
                  },
                  child: const Text(
                    'Mark All Read',
                    style: TextStyle(color: Colors.white),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<NotificationProvider>().loadNotifications(refresh: true);
            },
          ),
        ],
      ),
      body: Consumer<NotificationProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.notifications.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return LoadingOverlay(
            isLoading: provider.isLoading,
            child: RefreshIndicator(
              onRefresh: () => provider.loadNotifications(refresh: true),
              child: Column(
                children: [
                  // Unread count banner
                  if (provider.unreadCount > 0)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      color: AppColors.primary.withValues(alpha:0.1),
                      child: Text(
                        '${provider.unreadCount} unread notification${provider.unreadCount > 1 ? 's' : ''}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                  // Filters
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: NotificationFilters(),
                  ),

                  // Notifications List
                  Expanded(
                    child: provider.notifications.isEmpty && !provider.isLoading
                        ? _buildEmptyState()
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                            itemCount: provider.notifications.length + 
                                (provider.hasMorePages ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index < provider.notifications.length) {
                                return NotificationListItem(
                                  notification: provider.notifications[index],
                                  onTap: (notification) => _handleNotificationTap(notification),
                                  onDelete: (notification) => _deleteNotification(notification),
                                );
                              } else if (provider.hasMorePages) {
                                return const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(16),
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }
                              return null;
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none_outlined,
            size: 64,
            color: AppColors.textSecondary.withValues(alpha:0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No notifications',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You\'re all caught up! New notifications will appear here.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          CustomButton(
            text: 'Refresh',
            onPressed: () {
              context.read<NotificationProvider>().loadNotifications(refresh: true);
            },
            style: CustomButtonStyle.outline,
          ),
        ],
      ),
    );
  }

  Future<void> _handleNotificationTap(AppNotification notification) async {
    final provider = context.read<NotificationProvider>();
    
    // Mark as read if not already read
    if (!notification.isRead) {
      await provider.markAsRead(notification.id);
    }

    // Handle navigation based on notification type and data
    if (notification.data != null) {
      _navigateBasedOnNotification(notification);
    }
  }

  void _navigateBasedOnNotification(AppNotification notification) {
    final data = notification.data!;
    
    switch (notification.type) {
      case NotificationType.booking:
        if (data['booking_id'] != null) {
          Navigator.pushNamed(
            context,
            '/booking-details',
            arguments: data['booking_id'],
          );
        }
        break;
      case NotificationType.payment:
        if (data['bill_id'] != null) {
          Navigator.pushNamed(
            context,
            '/bill-details',
            arguments: data['bill_id'],
          );
        } else {
          Navigator.pushNamed(context, '/bills');
        }
        break;
      case NotificationType.complaint:
        if (data['complaint_id'] != null) {
          Navigator.pushNamed(
            context,
            '/complaint-details',
            arguments: data['complaint_id'],
          );
        } else {
          Navigator.pushNamed(context, '/complaints');
        }
        break;
      default:
        // For general, system, and marketing notifications, no specific navigation
        break;
    }
  }

  Future<void> _deleteNotification(AppNotification notification) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Notification'),
          content: const Text('Are you sure you want to delete this notification?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      await context.read<NotificationProvider>()
          .deleteNotification(notification.id);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notification deleted'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }
}
