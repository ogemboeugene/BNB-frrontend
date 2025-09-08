import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../providers/profile_provider.dart';
import '../widgets/profile_info_section.dart';
import '../widgets/profile_stats_section.dart';
import '../widgets/profile_actions_section.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// Profile screen displaying user information and account management
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().loadProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.pushNamed(context, '/edit-profile');
            },
          ),
        ],
      ),
      body: Consumer<ProfileProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.profile == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null && provider.profile == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load profile',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    provider.error!,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  CustomButton(
                    text: 'Retry',
                    onPressed: () => provider.loadProfile(),
                  ),
                ],
              ),
            );
          }

          return LoadingOverlay(
            isLoading: provider.isLoading,
            child: RefreshIndicator(
              onRefresh: () => provider.loadProfile(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Profile Info Section
                    ProfileInfoSection(profile: provider.profile),
                    const SizedBox(height: 24),

                    // Stats Section
                    ProfileStatsSection(profile: provider.profile),
                    const SizedBox(height: 24),

                    // Actions Section
                    ProfileActionsSection(
                      onEditProfile: () {
                        Navigator.pushNamed(context, '/edit-profile');
                      },
                      onChangePassword: () {
                        Navigator.pushNamed(context, '/change-password');
                      },
                      onSettings: () {
                        Navigator.pushNamed(context, '/settings');
                      },
                      onLogout: () {
                        _showLogoutDialog(context);
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                
                // Call AuthProvider logout to handle API call and clear tokens
                final authProvider = context.read<AuthProvider>();
                await authProvider.logout();
                
                // Clear profile data
                context.read<ProfileProvider>().logout();
                
                // Navigate to login using GoRouter
                if (context.mounted) {
                  context.go('/login');
                }
              },
              child: const Text(
                'Logout',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );
  }
}
