import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_preferences_provider.dart';
import '../data/models/user_preferences.dart';
import '../../../shared/widgets/section_header.dart';

/// Widget for managing communication preferences
class CommunicationPreferencesSection extends StatelessWidget {
  const CommunicationPreferencesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserPreferencesProvider>(
      builder: (context, provider, child) {
        final preferences = provider.preferences;

        return ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const SectionHeader(
              title: 'Communication Settings',
              subtitle: 'Manage how others can contact you',
            ),
            
            const SizedBox(height: 16.0),
            
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Preferred Contact Method'),
                    subtitle: Text(_getContactMethodDisplayName(preferences?.preferredContactMethod ?? 'email')),
                    leading: const Icon(Icons.contact_mail),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showContactMethodDialog(context, provider),
                  ),
                  
                  const Divider(height: 1),
                  
                  SwitchListTile(
                    title: const Text('Auto-Reply'),
                    subtitle: const Text('Automatically respond to messages'),
                    value: preferences?.autoReplyEnabled ?? false,
                    onChanged: provider.isUpdating 
                        ? null 
                        : (value) => _updateCommunicationPreference(
                            context, 
                            autoReplyEnabled: value,
                          ),
                    secondary: const Icon(Icons.auto_awesome),
                  ),
                  
                  if (preferences?.autoReplyEnabled == true) ...[
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Auto-Reply Message'),
                      subtitle: Text(
                        preferences?.autoReplyMessage?.isNotEmpty == true 
                            ? preferences!.autoReplyMessage!
                            : 'No message set',
                      ),
                      leading: const Icon(Icons.message),
                      trailing: const Icon(Icons.edit),
                      onTap: () => _showAutoReplyMessageDialog(context, provider),
                    ),
                  ],
                ],
              ),
            ),
            
            const SizedBox(height: 24.0),
            
            const SectionHeader(
              title: 'Response Settings',
              subtitle: 'Set expectations for your responses',
            ),
            
            const SizedBox(height: 16.0),
            
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Response Time Expectation'),
                    subtitle: const Text('Let guests know when to expect a response'),
                    leading: const Icon(Icons.schedule),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showResponseTimeDialog(context),
                  ),
                  
                  const Divider(height: 1),
                  
                  ListTile(
                    title: const Text('Availability Status'),
                    subtitle: const Text('Show when you\'re available to respond'),
                    leading: const Icon(Icons.online_prediction),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showAvailabilityStatusDialog(context),
                  ),
                  
                  const Divider(height: 1),
                  
                  ListTile(
                    title: const Text('Communication Guidelines'),
                    subtitle: const Text('Set guidelines for guest communication'),
                    leading: const Icon(Icons.rule),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showCommunicationGuidelinesDialog(context),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24.0),
            
            const SectionHeader(
              title: 'Quick Responses',
              subtitle: 'Manage your saved quick response templates',
            ),
            
            const SizedBox(height: 16.0),
            
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Greeting Message'),
                    subtitle: const Text('Default greeting for new guests'),
                    leading: const Icon(Icons.waving_hand),
                    trailing: const Icon(Icons.edit),
                    onTap: () => _showQuickResponseDialog(context, 'greeting'),
                  ),
                  
                  const Divider(height: 1),
                  
                  ListTile(
                    title: const Text('Check-in Instructions'),
                    subtitle: const Text('Standard check-in information'),
                    leading: const Icon(Icons.key),
                    trailing: const Icon(Icons.edit),
                    onTap: () => _showQuickResponseDialog(context, 'checkin'),
                  ),
                  
                  const Divider(height: 1),
                  
                  ListTile(
                    title: const Text('House Rules'),
                    subtitle: const Text('Standard house rules message'),
                    leading: const Icon(Icons.list_alt),
                    trailing: const Icon(Icons.edit),
                    onTap: () => _showQuickResponseDialog(context, 'rules'),
                  ),
                  
                  const Divider(height: 1),
                  
                  ListTile(
                    title: const Text('Thank You Message'),
                    subtitle: const Text('Post-stay thank you message'),
                    leading: const Icon(Icons.favorite),
                    trailing: const Icon(Icons.edit),
                    onTap: () => _showQuickResponseDialog(context, 'thankyou'),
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
                          Icons.tips_and_updates,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8.0),
                        Text(
                          'Communication Tips',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12.0),
                    _buildCommunicationTip(
                      context,
                      'Respond quickly',
                      'Aim to respond to guest messages within a few hours.',
                    ),
                    const SizedBox(height: 8.0),
                    _buildCommunicationTip(
                      context,
                      'Be clear and friendly',
                      'Use clear, friendly language to make guests feel welcome.',
                    ),
                    const SizedBox(height: 8.0),
                    _buildCommunicationTip(
                      context,
                      'Provide helpful information',
                      'Share local recommendations and important property details.',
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

  Widget _buildCommunicationTip(BuildContext context, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.lightbulb_outline,
          size: 16.0,
          color: Colors.amber,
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

  void _showContactMethodDialog(BuildContext context, UserPreferencesProvider provider) {
    final currentMethod = provider.preferences?.preferredContactMethod ?? 'email';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Preferred Contact Method'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ContactMethod.values.map((method) {
            return RadioListTile<String>(
              title: Text(method.displayName),
              value: method.apiValue,
              groupValue: currentMethod,
              onChanged: (value) {
                Navigator.pop(context);
                if (value != null) {
                  _updateCommunicationPreference(context, preferredContactMethod: value);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showAutoReplyMessageDialog(BuildContext context, UserPreferencesProvider provider) {
    final controller = TextEditingController(
      text: provider.preferences?.autoReplyMessage ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Auto-Reply Message'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Enter your auto-reply message...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _updateCommunicationPreference(
                context, 
                autoReplyMessage: controller.text,
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showResponseTimeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Response Time Expectation'),
        content: const Text(
          'This feature would allow setting response time expectations for guests.',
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

  void _showAvailabilityStatusDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Availability Status'),
        content: const Text(
          'This feature would allow setting availability status for responses.',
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

  void _showCommunicationGuidelinesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Communication Guidelines'),
        content: const Text(
          'This feature would allow setting communication guidelines for guests.',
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

  void _showQuickResponseDialog(BuildContext context, String type) {
    final title = _getQuickResponseTitle(type);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit $title'),
        content: TextField(
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Enter your $title...',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  String _getQuickResponseTitle(String type) {
    switch (type) {
      case 'greeting':
        return 'Greeting Message';
      case 'checkin':
        return 'Check-in Instructions';
      case 'rules':
        return 'House Rules';
      case 'thankyou':
        return 'Thank You Message';
      default:
        return 'Quick Response';
    }
  }

  Future<void> _updateCommunicationPreference(
    BuildContext context, {
    String? preferredContactMethod,
    bool? autoReplyEnabled,
    String? autoReplyMessage,
  }) async {
    final provider = context.read<UserPreferencesProvider>();
    
    final success = await provider.updateCommunicationPreferences(
      preferredContactMethod: preferredContactMethod,
      autoReplyEnabled: autoReplyEnabled,
      autoReplyMessage: autoReplyMessage,
    );

    if (context.mounted && !success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Failed to update communication preferences'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _getContactMethodDisplayName(String method) {
    switch (method) {
      case 'email':
        return 'Email';
      case 'phone':
        return 'Phone';
      case 'sms':
        return 'SMS';
      default:
        return method;
    }
  }
}