import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/app_colors.dart';
import '../auth/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final userProfileAsync = ref.watch(userProfileProvider);
    final user = authState.valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context, user, userProfileAsync),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(context, 'Your Practice'),
                  const SizedBox(height: 16),
                  _buildStatsGrid(userProfileAsync),
                  const SizedBox(height: 32),
                  _buildSectionTitle(context, 'Settings'),
                  const SizedBox(height: 16),
                  _buildSettingsList(ref),
                  const SizedBox(height: 100), // Space for bottom nav
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, dynamic user, AsyncValue<Map<String, dynamic>?> userProfileAsync) {
    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.primary,
                AppColors.primary.withOpacity(0.8),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              userProfileAsync.when(
                data: (profile) {
                  final username = profile?['username'] ?? 'Yoga Enthusiast';
                  final initials = username.trim().split(' ').map((e) => e[0].toUpperCase()).take(2).join();
                  return Column(
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            initials,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        username,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  );
                },
                loading: () => const Text(
                  'Loading...',
                  style: TextStyle(color: AppColors.white, fontSize: 18),
                ),
                error: (_, __) => const Text(
                  'Yoga Enthusiast',
                  style: TextStyle(color: AppColors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                user?.email ?? 'Practice every day',
                style: TextStyle(
                  color: AppColors.white.withOpacity(0.9),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
    );
  }

  Widget _buildStatsGrid(AsyncValue<Map<String, dynamic>?> userProfileAsync) {
    return userProfileAsync.when(
      data: (profile) {
        final completed = profile?['totalPosesCompleted']?.toString() ?? '0';
        final streak = profile?['currentStreak']?.toString() ?? '0';
        final level = profile?['userLevel'] ?? 'Beginner';
        final totalMinutes = (profile?['totalMinutesPracticed'] ?? 0.0).toDouble();
        final hours = (totalMinutes / 60.0).toStringAsFixed(1);

        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.3,
          children: [
            _buildStatCard('Total Hours', hours, LucideIcons.clock, Colors.orange),
            _buildStatCard('Completed', completed, LucideIcons.checkCircle, Colors.green),
            _buildStatCard('Streak', '$streak Days', LucideIcons.flame, Colors.red),
            _buildStatCard('Level', level, LucideIcons.award, Colors.purple),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12), // Slightly reduced padding
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 22), // Slightly reduced icon size
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16, // Slightly reduced font size
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11, // Slightly reduced font size
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsList(WidgetRef ref) {
    return Builder(builder: (context) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            _buildSettingsItem(
              LucideIcons.history,
              'Practice History',
              () => context.push('/history'),
            ),
            _buildDivider(),
            _buildSettingsItem(
              LucideIcons.heart,
              'Favorite Poses',
              () => context.push('/favorites'),
            ),
            _buildDivider(),
            _buildSettingsItem(
              LucideIcons.user,
              'Account Settings',
              () => context.push('/account-settings'),
            ),
            _buildDivider(),
            _buildSettingsItem(
              LucideIcons.bell,
              'Notifications',
              () => context.push('/notification-settings'),
            ),
            _buildDivider(),
            _buildSettingsItem(
              LucideIcons.shield,
              'Privacy Policy',
              () => context.push('/privacy-policy'),
            ),
            _buildDivider(),
            _buildSettingsItem(
              LucideIcons.logOut,
              'Log Out',
              () => ref.read(authServiceProvider).signOut(),
              isDestructive: true,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildSettingsItem(IconData icon, String title, VoidCallback onTap, {bool isDestructive = false}) {
    return ListTile(
      onTap: onTap,
      leading: Icon(
        icon,
        color: isDestructive ? Colors.red : AppColors.textPrimary,
        size: 22,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? Colors.red : AppColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(LucideIcons.chevronRight, size: 18, color: AppColors.textSecondary),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, indent: 56, endIndent: 16, color: AppColors.border);
  }
}
