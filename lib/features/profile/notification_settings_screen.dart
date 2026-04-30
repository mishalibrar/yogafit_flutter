import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/app_colors.dart';
import '../auth/auth_provider.dart';
import '../../core/services/notification_service.dart';

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends ConsumerState<NotificationSettingsScreen> {
  bool pushNotifications = true;
  bool emailNotifications = false;
  bool workoutReminders = true;
  bool newClasses = true;
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      final profile = ref.watch(userProfileProvider).value;
      if (profile != null) {
        final settings = profile['notificationSettings'] as Map<String, dynamic>? ?? {};
        setState(() {
          pushNotifications = settings['pushNotifications'] ?? true;
          emailNotifications = settings['emailNotifications'] ?? false;
          workoutReminders = settings['workoutReminders'] ?? true;
          newClasses = settings['newClasses'] ?? true;
          _isInitialized = true;
        });
      }
    }
  }

  Future<void> _updateSettings(String key, bool value) async {
    setState(() {
      if (key == 'pushNotifications') pushNotifications = value;
      if (key == 'emailNotifications') emailNotifications = value;
      if (key == 'workoutReminders') workoutReminders = value;
      if (key == 'newClasses') newClasses = value;
    });

    final user = ref.read(authStateProvider).value;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'notificationSettings.$key': value,
      });

      NotificationService.sendInternalNotification(
        title: 'Settings Updated ⚙️',
        body: '$key is now ${value ? 'enabled' : 'disabled'}.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
          'Notification Settings',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          _buildSection('General', [
            _buildSwitchTile(
              'Push Notifications', 
              pushNotifications, 
              (val) => _updateSettings('pushNotifications', val)
            ),
            _buildSwitchTile(
              'Email Notifications', 
              emailNotifications, 
              (val) => _updateSettings('emailNotifications', val)
            ),
          ]),
          const SizedBox(height: 24),
          _buildSection('Alerts', [
            _buildSwitchTile(
              'Workout Reminders', 
              workoutReminders, 
              (val) => _updateSettings('workoutReminders', val)
            ),
            _buildSwitchTile(
              'New Classes Available', 
              newClasses, 
              (val) => _updateSettings('newClasses', val)
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 12),
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSwitchTile(String title, bool value, Function(bool) onChanged) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeColor: AppColors.primary,
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
