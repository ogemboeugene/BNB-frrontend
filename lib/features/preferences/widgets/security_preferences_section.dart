import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_preferences_provider.dart';
import '../../../shared/widgets/section_header.dart';

/// Widget for managing security preferences
class SecurityPreferencesSection extends StatelessWidget {
  const SecurityPreferencesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserPreferencesProvider>(
      builder: (context, provider, child) {
        final preferences = provider.preferences;

        return ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const SectionHeader(
              title: 'Security Settings',
              subtitle: 'Keep your account secure',
            ),
            
            const SizedBox(height: 16.0),
            
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Two-Factor Authentication'),
                    subtitle: Text(
                      preferences?.twoFactorEnabled == true 
                          ? 'Enabled - Your account is protected with 2FA'
                          : 'Disabled - Enable for better security',
                    ),
                    leading: Icon(
                      preferences?.twoFactorEnabled == true 
                          ? Icons.security 
                          : Icons.security_outlined,
                      color: preferences?.twoFactorEnabled == true 
                          ? Colors.green 
                          : Colors.orange,
                    ),
                    trailing: Switch(
                      value: preferences?.twoFactorEnabled ?? false,
                      onChanged: provider.isUpdating 
                          ? null 
                          : (value) => _toggleTwoFactor(context, provider, value),
                    ),
                  ),
                  
                  const Divider(height: 1),
                  
                  SwitchListTile(
                    title: const Text('Login Alerts'),
                    subtitle: const Text('Get notified when someone logs into your account'),
                    value: preferences?.loginAlerts ?? true,
                    onChanged: provider.isUpdating 
                        ? null 
                        : (value) => _updateSecurityPreference(
                            context, 
                            loginAlerts: value,
                          ),
                    secondary: const Icon(Icons.login),
                  ),
                  
                  const Divider(height: 1),
                  
                  ListTile(
                    title: const Text('Session Timeout'),
                    subtitle: Text('Auto logout after ${preferences?.sessionTimeout ?? 30} minutes of inactivity'),
                    leading: const Icon(Icons.timer),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showSessionTimeoutDialog(context, provider),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24.0),
            
            const SectionHeader(
              title: 'Account Security',
              subtitle: 'Manage your account security options',
            ),
            
            const SizedBox(height: 16.0),
            
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Change Password'),
                    subtitle: const Text('Update your account password'),
                    leading: const Icon(Icons.lock_outline),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showChangePasswordDialog(context),
                  ),
                  
                  const Divider(height: 1),
                  
                  ListTile(
                    title: const Text('Active Sessions'),
                    subtitle: const Text('View and manage active login sessions'),
                    leading: const Icon(Icons.devices),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showActiveSessionsDialog(context),
                  ),
                  
                  const Divider(height: 1),
                  
                  ListTile(
                    title: const Text('Security Log'),
                    subtitle: const Text('View recent security-related activities'),
                    leading: const Icon(Icons.history),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showSecurityLogDialog(context),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24.0),
            
            Card(
              color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.security,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8.0),
                        Text(
                          'Security Tips',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12.0),
                    _buildSecurityTip(
                      context,
                      'Use a strong, unique password',
                      'Create a password with at least 8 characters, including uppercase, lowercase, numbers, and special characters.',
                    ),
                    const SizedBox(height: 8.0),
                    _buildSecurityTip(
                      context,
                      'Enable two-factor authentication',
                      'Add an extra layer of security to your account with 2FA.',
                    ),
                    const SizedBox(height: 8.0),
                    _buildSecurityTip(
                      context,
                      'Keep your app updated',
                      'Always use the latest version of the app for the best security.',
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

  Widget _buildSecurityTip(BuildContext context, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.check_circle,
          size: 16.0,
          color: Colors.green,
        ),
        const SizedBox(width: 8.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _toggleTwoFactor(BuildContext context, UserPreferencesProvider provider, bool enable) async {
    if (enable) {
      // Enable 2FA
      final result = await provider.enableTwoFactor();
      if (context.mounted) {
        if (result != null) {
          // Show QR code dialog for setup
          _showTwoFactorSetupDialog(context, result);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(provider.error ?? 'Failed to enable two-factor authentication'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } else {
      // Disable 2FA - requires password confirmation
      _showDisableTwoFactorDialog(context, provider);
    }
  }

  void _showTwoFactorSetupDialog(BuildContext context, Map<String, dynamic> setupData) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Setup Two-Factor Authentication'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Scan this QR code with your authenticator app:'),
            const SizedBox(height: 16.0),
            // In a real app, you would display the QR code here
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: const Center(
                child: Text('QR Code\n(Not implemented in demo)'),
              ),
            ),
            const SizedBox(height: 16.0),
            Text('Backup codes: ${setupData['backup_codes']?.join(', ') ?? 'N/A'}'),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _showDisableTwoFactorDialog(BuildContext context, UserPreferencesProvider provider) {
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Disable Two-Factor Authentication'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter your password to disable two-factor authentication:'),
            const SizedBox(height: 16.0),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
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
              final success = await provider.disableTwoFactor(passwordController.text);
              
              if (context.mounted && !success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(provider.error ?? 'Failed to disable two-factor authentication'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Disable'),
          ),
        ],
      ),
    );
  }

  void _showSessionTimeoutDialog(BuildContext context, UserPreferencesProvider provider) {
    final currentTimeout = provider.preferences?.sessionTimeout ?? 30;
    final timeouts = [15, 30, 60, 120, 240];
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Session Timeout'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: timeouts.map((timeout) {
            return RadioListTile<int>(
              title: Text('$timeout minutes'),
              value: timeout,
              groupValue: currentTimeout,
              onChanged: (value) {
                Navigator.pop(context);
                if (value != null) {
                  _updateSecurityPreference(context, sessionTimeout: value);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    // In a real app, this would navigate to change password screen
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Password'),
        content: const Text(
          'This would navigate to a password change form in a real application.',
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

  void _showActiveSessionsDialog(BuildContext context) {
    // In a real app, this would show active sessions
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Active Sessions'),
        content: const Text(
          'This would display active login sessions in a real application.',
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

  void _showSecurityLogDialog(BuildContext context) {
    // In a real app, this would show security log
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Security Log'),
        content: const Text(
          'This would display security-related activities in a real application.',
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

  Future<void> _updateSecurityPreference(
    BuildContext context, {
    bool? twoFactorEnabled,
    bool? loginAlerts,
    int? sessionTimeout,
  }) async {
    final provider = context.read<UserPreferencesProvider>();
    
    final success = await provider.updateSecurityPreferences(
      twoFactorEnabled: twoFactorEnabled,
      loginAlerts: loginAlerts,
      sessionTimeout: sessionTimeout,
    );

    if (context.mounted && !success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Failed to update security preferences'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}