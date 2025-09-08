import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_preferences_provider.dart';
import '../data/models/user_preferences.dart' as user_preferences;
import '../../../shared/widgets/section_header.dart';

/// Widget for managing app preferences
class AppPreferencesSection extends StatelessWidget {
  const AppPreferencesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserPreferencesProvider>(
      builder: (context, provider, child) {
        final preferences = provider.preferences;

        return ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const SectionHeader(
              title: 'App Settings',
              subtitle: 'Customize your app experience',
            ),
            
            const SizedBox(height: 16.0),
            
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Theme'),
                    subtitle: Text(_getThemeDisplayName(preferences?.themeMode ?? 'system')),
                    leading: const Icon(Icons.palette),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showThemeDialog(context, provider),
                  ),
                  
                  const Divider(height: 1),
                  
                  ListTile(
                    title: const Text('Language'),
                    subtitle: Text(provider.getLanguageName(preferences?.languageCode ?? 'en')),
                    leading: const Icon(Icons.language),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showLanguageDialog(context, provider),
                  ),
                  
                  const Divider(height: 1),
                  
                  ListTile(
                    title: const Text('Currency'),
                    subtitle: Text('${preferences?.currencyCode ?? 'USD'} (${provider.getCurrencySymbol(preferences?.currencyCode ?? 'USD')})'),
                    leading: const Icon(Icons.attach_money),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showCurrencyDialog(context, provider),
                  ),
                  
                  const Divider(height: 1),
                  
                  ListTile(
                    title: const Text('Timezone'),
                    subtitle: Text(provider.getTimezoneDisplayName(preferences?.timezone ?? 'UTC')),
                    leading: const Icon(Icons.schedule),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showTimezoneDialog(context, provider),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24.0),
            
            const SectionHeader(
              title: 'Display Settings',
              subtitle: 'Customize how information is displayed',
            ),
            
            const SizedBox(height: 16.0),
            
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Date Format'),
                    subtitle: Text(_getDateFormatDisplayName(preferences?.dateFormat ?? 'MM/dd/yyyy')),
                    leading: const Icon(Icons.calendar_today),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showDateFormatDialog(context, provider),
                  ),
                  
                  const Divider(height: 1),
                  
                  ListTile(
                    title: const Text('Time Format'),
                    subtitle: Text(_getTimeFormatDisplayName(preferences?.timeFormat ?? '12h')),
                    leading: const Icon(Icons.access_time),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showTimeFormatDialog(context, provider),
                  ),
                  
                  const Divider(height: 1),
                  
                  ListTile(
                    title: const Text('Distance Unit'),
                    subtitle: Text(_getDistanceUnitDisplayName(preferences?.distanceUnit ?? 'km')),
                    leading: const Icon(Icons.straighten),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showDistanceUnitDialog(context, provider),
                  ),
                  
                  const Divider(height: 1),
                  
                  ListTile(
                    title: const Text('Items per Page'),
                    subtitle: Text('${preferences?.itemsPerPage ?? 10} items'),
                    leading: const Icon(Icons.view_list),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showItemsPerPageDialog(context, provider),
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

  void _showThemeDialog(BuildContext context, UserPreferencesProvider provider) {
    final currentTheme = provider.preferences?.themeMode ?? 'system';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: user_preferences.ThemeMode.values.map((theme) {
            return RadioListTile<String>(
              title: Text(theme.displayName),
              value: theme.apiValue,
              groupValue: currentTheme,
              onChanged: (value) {
                Navigator.pop(context);
                if (value != null) {
                  _updateAppPreference(context, themeMode: value);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, UserPreferencesProvider provider) {
    final currentLanguage = provider.preferences?.languageCode ?? 'en';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Language'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: provider.availableLanguages.length,
            itemBuilder: (context, index) {
              final language = provider.availableLanguages[index];
              return RadioListTile<String>(
                title: Text(language['name'] ?? ''),
                value: language['code'] ?? '',
                groupValue: currentLanguage,
                onChanged: (value) {
                  Navigator.pop(context);
                  if (value != null) {
                    _updateAppPreference(context, languageCode: value);
                  }
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _showCurrencyDialog(BuildContext context, UserPreferencesProvider provider) {
    final currentCurrency = provider.preferences?.currencyCode ?? 'USD';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Currency'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: provider.availableCurrencies.length,
            itemBuilder: (context, index) {
              final currency = provider.availableCurrencies[index];
              return RadioListTile<String>(
                title: Text('${currency['name']} (${currency['symbol']})'),
                subtitle: Text(currency['code'] ?? ''),
                value: currency['code'] ?? '',
                groupValue: currentCurrency,
                onChanged: (value) {
                  Navigator.pop(context);
                  if (value != null) {
                    _updateAppPreference(context, currencyCode: value);
                  }
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _showTimezoneDialog(BuildContext context, UserPreferencesProvider provider) {
    final currentTimezone = provider.preferences?.timezone ?? 'UTC';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Timezone'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: provider.availableTimezones.length,
            itemBuilder: (context, index) {
              final timezone = provider.availableTimezones[index];
              return RadioListTile<String>(
                title: Text(provider.getTimezoneDisplayName(timezone)),
                value: timezone,
                groupValue: currentTimezone,
                onChanged: (value) {
                  Navigator.pop(context);
                  if (value != null) {
                    _updateAppPreference(context, timezone: value);
                  }
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _showDateFormatDialog(BuildContext context, UserPreferencesProvider provider) {
    final currentFormat = provider.preferences?.dateFormat ?? 'MM/dd/yyyy';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Date Format'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: user_preferences.DateFormat.values.map((format) {
            return RadioListTile<String>(
              title: Text(format.displayName),
              subtitle: Text('Example: ${_getDateExample(format.apiValue)}'),
              value: format.apiValue,
              groupValue: currentFormat,
              onChanged: (value) {
                Navigator.pop(context);
                if (value != null) {
                  _updateAppPreference(context, dateFormat: value);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showTimeFormatDialog(BuildContext context, UserPreferencesProvider provider) {
    final currentFormat = provider.preferences?.timeFormat ?? '12h';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Time Format'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: user_preferences.TimeFormat.values.map((format) {
            return RadioListTile<String>(
              title: Text(format.displayName),
              subtitle: Text('Example: ${_getTimeExample(format.apiValue)}'),
              value: format.apiValue,
              groupValue: currentFormat,
              onChanged: (value) {
                Navigator.pop(context);
                if (value != null) {
                  _updateAppPreference(context, timeFormat: value);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showDistanceUnitDialog(BuildContext context, UserPreferencesProvider provider) {
    final currentUnit = provider.preferences?.distanceUnit ?? 'km';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Distance Unit'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: user_preferences.DistanceUnit.values.map((unit) {
            return RadioListTile<String>(
              title: Text(unit.displayName),
              value: unit.apiValue,
              groupValue: currentUnit,
              onChanged: (value) {
                Navigator.pop(context);
                if (value != null) {
                  _updateAppPreference(context, distanceUnit: value);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showItemsPerPageDialog(BuildContext context, UserPreferencesProvider provider) {
    final currentItems = provider.preferences?.itemsPerPage ?? 10;
    final items = [5, 10, 15, 20, 25, 50];
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Items per Page'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: items.map((count) {
            return RadioListTile<int>(
              title: Text('$count items'),
              value: count,
              groupValue: currentItems,
              onChanged: (value) {
                Navigator.pop(context);
                if (value != null) {
                  _updateAppPreference(context, itemsPerPage: value);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Future<void> _updateAppPreference(
    BuildContext context, {
    String? themeMode,
    String? languageCode,
    String? currencyCode,
    String? timezone,
    String? dateFormat,
    String? timeFormat,
    String? distanceUnit,
    int? itemsPerPage,
  }) async {
    final provider = context.read<UserPreferencesProvider>();
    
    final success = await provider.updateAppPreferences(
      themeMode: themeMode,
      languageCode: languageCode,
      currencyCode: currencyCode,
      timezone: timezone,
      dateFormat: dateFormat,
      timeFormat: timeFormat,
      distanceUnit: distanceUnit,
      itemsPerPage: itemsPerPage,
    );

    if (context.mounted && !success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Failed to update app preferences'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _getThemeDisplayName(String theme) {
    switch (theme) {
      case 'light':
        return 'Light';
      case 'dark':
        return 'Dark';
      case 'system':
        return 'System Default';
      default:
        return theme;
    }
  }

  String _getDateFormatDisplayName(String format) {
    switch (format) {
      case 'MM/dd/yyyy':
        return 'MM/DD/YYYY';
      case 'dd/MM/yyyy':
        return 'DD/MM/YYYY';
      case 'yyyy-MM-dd':
        return 'YYYY-MM-DD';
      default:
        return format;
    }
  }

  String _getTimeFormatDisplayName(String format) {
    switch (format) {
      case '12h':
        return '12 Hour';
      case '24h':
        return '24 Hour';
      default:
        return format;
    }
  }

  String _getDistanceUnitDisplayName(String unit) {
    switch (unit) {
      case 'km':
        return 'Kilometers';
      case 'miles':
        return 'Miles';
      default:
        return unit;
    }
  }

  String _getDateExample(String format) {
    final now = DateTime.now();
    switch (format) {
      case 'MM/dd/yyyy':
        return '${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}/${now.year}';
      case 'dd/MM/yyyy':
        return '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
      case 'yyyy-MM-dd':
        return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      default:
        return format;
    }
  }

  String _getTimeExample(String format) {
    final now = DateTime.now();
    switch (format) {
      case '12h':
        final hour = now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
        final period = now.hour >= 12 ? 'PM' : 'AM';
        return '$hour:${now.minute.toString().padLeft(2, '0')} $period';
      case '24h':
        return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      default:
        return format;
    }
  }
}