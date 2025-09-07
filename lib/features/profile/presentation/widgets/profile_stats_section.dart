import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/user_profile.dart';

/// Widget displaying user profile statistics
class ProfileStatsSection extends StatelessWidget {
  final UserProfile? profile;

  const ProfileStatsSection({
    super.key,
    required this.profile,
  });

  @override
  Widget build(BuildContext context) {
    if (profile?.stats == null) {
      return const SizedBox.shrink();
    }

    final stats = profile!.stats!;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Statistics',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          
          // First row of stats
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total BNBs',
                  stats.totalBnbs.toString(),
                  Icons.home,
                  AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Active BNBs',
                  stats.activeBnbs.toString(),
                  Icons.check_circle,
                  AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Second row of stats
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Bookings',
                  stats.totalBookings.toString(),
                  Icons.calendar_month,
                  AppColors.info,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Reviews',
                  stats.totalReviews.toString(),
                  Icons.star,
                  AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Third row of stats
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Avg Rating',
                  stats.averageRating.toStringAsFixed(1),
                  Icons.star_rate,
                  AppColors.warning,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Earnings',
                  '\$${stats.totalEarnings.toStringAsFixed(0)}',
                  Icons.attach_money,
                  AppColors.success,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha:0.2)),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 24,
            color: color,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
