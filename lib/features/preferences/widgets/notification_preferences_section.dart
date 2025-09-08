import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_preferences_provider.dart';
import '../../../shared/widgets/section_header.dart';

/// Widget for managing notification preferences
class NotificationPreferencesSection extends StatelessWidget {
  const NotificationPreferencesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserPreferencesProvider>(
      builder: (context, provider, child) {
        final preferences = provider.preferences;

        return ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const SectionHeader(
              title: 'Notification Settings',
              subtitle: 'Choose how you want to be notified',
            ),
            
            const SizedBox(height: 16.0),
            
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Email Notifications'),
                    subtitle: const Text('Receive notifications via email'),
                    value: preferences?.emailNotifications ?? true,
                    onChanged: provider.isUpdating 
                        ? null 
                        : (value) => _updateNotificationPreference(
                            context, 
                            emailNotifications: value,
                          ),
                    secondary: const Icon(Icons.email),
                  ),
                  
                  const Divider(height: 1),
                  
                  SwitchListTile(
                    title: const Text('Push Notifications'),
                    subtitle: const Text('Receive push notifications on your device'),
                    value: preferences?.pushNotifications ?? true,
                    onChanged: provider.isUpdating 
                        ? null 
                        : (value) => _updateNotificationPreference(
                            context, 
                            pushNotifications: value,
                          ),
                    secondary: const Icon(Icons.notifications),
                  ),
                  
                  const Divider(height: 1),
                  
                  SwitchListTile(
                    title: const Text('SMS Notifications'),
                    subtitle: const Text('Receive notifications via SMS'),
                    value: preferences?.smsNotifications ?? false,
                    onChanged: provider.isUpdating 
                        ? null 
                        : (value) => _updateNotificationPreference(
                            context, 
                            smsNotifications: value,
                          ),
                    secondary: const Icon(Icons.sms),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24.0),
            
            const SectionHeader(
              title: 'Notification Types',
              subtitle: 'Choose which types of notifications to receive',
            ),
            
            const SizedBox(height: 16.0),
            
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Booking Notifications'),
                    subtitle: const Text('New bookings, cancellations, and updates'),
                    value: preferences?.bookingNotifications ?? true,
                    onChanged: provider.isUpdating 
                        ? null 
                        : (value) => _updateNotificationPreference(
                            context, 
                            bookingNotifications: value,
                          ),
                    secondary: const Icon(Icons.book_online),
                  ),
                  
                  const Divider(height: 1),
                  
                  SwitchListTile(
                    title: const Text('Review Notifications'),
                    subtitle: const Text('New reviews and review responses'),
                    value: preferences?.reviewNotifications ?? true,
                    onChanged: provider.isUpdating 
                        ? null 
                        : (value) => _updateNotificationPreference(
                            context, 
                            reviewNotifications: value,
                          ),
                    secondary: const Icon(Icons.star),
                  ),
                  
                  const Divider(height: 1),
                  
                  SwitchListTile(
                    title: const Text('Marketing Notifications'),
                    subtitle: const Text('Promotional offers and updates'),
                    value: preferences?.marketingNotifications ?? false,
                    onChanged: provider.isUpdating 
                        ? null 
                        : (value) => _updateNotificationPreference(
                            context, 
                            marketingNotifications: value,
                          ),
                    secondary: const Icon(Icons.campaign),
                  ),
                ],
              ),
            ),
            
            if (provider.isUpdating) ...[
              const SizedBox(height: 16.0),
              const Center(
                child: CircularProgressIndicator(),
              ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _updateNotificationPreference(
    BuildContext context, {
    bool? emailNotifications,
    bool? pushNotifications,
    bool? smsNotifications,
    bool? bookingNotifications,
    bool? reviewNotifications,
    bool? marketingNotifications,
  }) async {
    final provider = context.read<UserPreferencesProvider>();
    
    final success = await provider.updateNotificationPreferences(
      emailNotifications: emailNotifications,
      pushNotifications: pushNotifications,
      smsNotifications: smsNotifications,
      bookingNotifications: bookingNotifications,
      reviewNotifications: reviewNotifications,
      marketingNotifications: marketingNotifications,
    );

    if (context.mounted && !success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Failed to update notification preferences'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}