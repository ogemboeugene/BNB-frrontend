import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_preferences_provider.dart';
import '../data/models/user_preferences.dart';
import '../../../shared/widgets/section_header.dart';

/// Widget for managing privacy preferences
class PrivacyPreferencesSection extends StatelessWidget {
  const PrivacyPreferencesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserPreferencesProvider>(
      builder: (context, provider, child) {
        final preferences = provider.preferences;

        return ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const SectionHeader(
              title: 'Privacy Settings',
              subtitle: 'Control your privacy and data sharing',
            ),
            
            const SizedBox(height: 16.0),
            
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Profile Visibility'),
                    subtitle: Text(_getProfileVisibilityDisplayName(preferences?.profileVisibility ?? 'public')),
                    leading: const Icon(Icons.visibility),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showProfileVisibilityDialog(context, provider),
                  ),
                  
                  const Divider(height: 1),
                  
                  SwitchListTile(
                    title: const Text('Data Sharing'),
                    subtitle: const Text('Share anonymized data for service improvement'),
                    value: preferences?.dataSharing ?? false,
                    onChanged: provider.isUpdating 
                        ? null 
                        : (value) => _updatePrivacyPreference(
                            context, 
                            dataSharing: value,
                          ),
                    secondary: const Icon(Icons.share),
                  ),
                  
                  const Divider(height: 1),
                  
                  SwitchListTile(
                    title: const Text('Analytics Tracking'),
                    subtitle: const Text('Allow analytics for app improvement'),
                    value: preferences?.analyticsTracking ?? true,
                    onChanged: provider.isUpdating 
                        ? null 
                        : (value) => _updatePrivacyPreference(
                            context, 
                            analyticsTracking: value,
                          ),
                    secondary: const Icon(Icons.analytics),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24.0),
            
            const SectionHeader(
              title: 'Data Management',
              subtitle: 'Manage your personal data',
            ),
            
            const SizedBox(height: 16.0),
            
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Export Data'),
                    subtitle: const Text('Download a copy of your data'),
                    leading: const Icon(Icons.download),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _exportData(context, provider),
                  ),
                  
                  const Divider(height: 1),
                  
                  ListTile(
                    title: const Text('Delete Account'),
                    subtitle: const Text('Permanently delete your account and data'),
                    leading: const Icon(Icons.delete_forever, color: Colors.red),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showDeleteAccountDialog(context, provider),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24.0),
            
            Card(
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8.0),
                        Text(
                          'Privacy Notice',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      'Your privacy is important to us. We collect and use your data according to our Privacy Policy. You can control how your data is used through these settings.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12.0),
                    TextButton(
                      onPressed: () => _viewPrivacyPolicy(context),
                      child: const Text('View Privacy Policy'),
                    ),
                  ],
                ),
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

  void _showProfileVisibilityDialog(BuildContext context, UserPreferencesProvider provider) {
    final currentVisibility = provider.preferences?.profileVisibility ?? 'public';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Profile Visibility'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ProfileVisibility.values.map((visibility) {
            return RadioListTile<String>(
              title: Text(visibility.displayName),
              subtitle: Text(_getVisibilityDescription(visibility.apiValue)),
              value: visibility.apiValue,
              selected: visibility.apiValue == currentVisibility,
              onChanged: (value) {
                Navigator.pop(context);
                if (value != null) {
                  _updatePrivacyPreference(context, profileVisibility: value);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _exportData(BuildContext context, UserPreferencesProvider provider) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Preparing data export...'),
        duration: Duration(seconds: 2),
      ),
    );

    final data = await provider.exportUserData();
    
    if (context.mounted) {
      if (data != null) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Export Complete'),
            content: const Text(
              'Your data has been exported successfully. In a real app, this would be saved as a file or shared.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to export data'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showDeleteAccountDialog(BuildContext context, UserPreferencesProvider provider) {
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This will permanently delete your account and all associated data. This action cannot be undone.',
              style: TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16.0),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Enter your password to confirm',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (passwordController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter your password'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              Navigator.pop(context);
              final success = await provider.deleteAccount(passwordController.text);
              
              if (context.mounted) {
                if (success) {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                    (route) => false,
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(provider.error ?? 'Failed to delete account'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete Account'),
          ),
        ],
      ),
    );
  }

  void _viewPrivacyPolicy(BuildContext context) {
    // In a real app, this would navigate to privacy policy screen
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const Text(
          'This would display the full privacy policy in a real application.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _updatePrivacyPreference(
    BuildContext context, {
    String? profileVisibility,
    bool? dataSharing,
    bool? analyticsTracking,
  }) async {
    final provider = context.read<UserPreferencesProvider>();
    
    final success = await provider.updatePrivacyPreferences(
      profileVisibility: profileVisibility,
      dataSharing: dataSharing,
      analyticsTracking: analyticsTracking,
    );

    if (context.mounted && !success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Failed to update privacy preferences'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _getProfileVisibilityDisplayName(String visibility) {
    switch (visibility) {
      case 'public':
        return 'Public';
      case 'private':
        return 'Private';
      case 'friends':
        return 'Friends Only';
      default:
        return visibility;
    }
  }

  String _getVisibilityDescription(String visibility) {
    switch (visibility) {
      case 'public':
        return 'Anyone can see your profile';
      case 'private':
        return 'Only you can see your profile';
      case 'friends':
        return 'Only your friends can see your profile';
      default:
        return '';
    }
  }
}