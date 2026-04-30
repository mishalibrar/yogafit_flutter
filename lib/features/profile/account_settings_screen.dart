import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import '../auth/auth_provider.dart';
import '../../core/services/notification_service.dart';

class AccountSettingsScreen extends ConsumerWidget {
  const AccountSettingsScreen({super.key});

  Future<void> _showChangeNameDialog(BuildContext context, WidgetRef ref, String currentName) async {
    final controller = TextEditingController(text: currentName);
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter new name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                final user = ref.read(authStateProvider).value;
                if (user != null) {
                  await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
                    'username': newName,
                  });
                  NotificationService.sendInternalNotification(
                    title: 'Name Changed 👤',
                    body: 'Your username has been updated to $newName.',
                  );
                  if (context.mounted) Navigator.pop(context);
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _handlePasswordReset(BuildContext context, String email) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      NotificationService.sendInternalNotification(
        title: 'Security Alert 🔐',
        body: 'A password reset email has been sent to $email.',
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Password reset email sent to $email')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _showDeleteAccountDialog(BuildContext context, WidgetRef ref) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account', style: TextStyle(color: Colors.red)),
        content: const Text('Are you sure you want to delete your account? This action is permanent and will remove all your practice history.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final user = ref.read(authStateProvider).value;
              if (user != null) {
                // Delete user data from Firestore
                await FirebaseFirestore.instance.collection('users').doc(user.uid).delete();
                // Delete user from Firebase Auth
                await user.delete();
                if (context.mounted) {
                  Navigator.pop(context);
                  // Auth state listener in main.dart will redirect to login
                }
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final userProfile = ref.watch(userProfileProvider).value;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Account Settings',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            _buildProfileHeader(user, userProfile),
            const SizedBox(height: 32),
            _buildSettingsSection([
              _buildSettingTile(
                'Change Name', 
                LucideIcons.user, 
                onTap: () => _showChangeNameDialog(context, ref, userProfile?['username'] ?? ''),
              ),
              _buildSettingTile(
                'Change Email', 
                LucideIcons.mail,
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Email change requires re-authentication for security.')),
                ),
              ),
              _buildSettingTile(
                'Change Password', 
                LucideIcons.lock,
                onTap: () => _handlePasswordReset(context, user?.email ?? ''),
              ),
            ]),
            const SizedBox(height: 24),
            _buildSettingsSection([
              _buildSettingTile(
                'Delete Account', 
                LucideIcons.trash2, 
                isDestructive: true,
                onTap: () => _showDeleteAccountDialog(context, ref),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(User? user, Map<String, dynamic>? profile) {
    final username = profile?['username'] ?? 'Yoga Enthusiast';
    final initials = username.trim().split(' ').map((e) => e[0].toUpperCase()).take(2).join();

    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary.withOpacity(0.1),
          ),
          child: Center(
            child: Text(
              initials,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          username,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          user?.email ?? '',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsSection(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSettingTile(String title, IconData icon, {bool isDestructive = false, required VoidCallback onTap}) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.red : AppColors.textPrimary, size: 20),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? Colors.red : AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(LucideIcons.chevronRight, size: 16, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }
}
