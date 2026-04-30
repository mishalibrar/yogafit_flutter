import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../auth/auth_provider.dart';
import '../../core/services/notification_service.dart';

final historyProvider = Provider((ref) => HistoryService(ref));

class HistoryService {
  final Ref _ref;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  HistoryService(this._ref);

  Future<void> addExerciseRecord({
    required int poseId,
    required String poseName,
    required int durationSeconds,
  }) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null) return;

    final userDoc = await _firestore.collection('users').doc(user.uid).get();
    final userData = userDoc.data() ?? {};
    
    int currentStreak = userData['currentStreak'] ?? 0;
    Timestamp? lastPractice = userData['lastPracticeDate'];
    
    final now = DateTime.now();
    bool shouldIncrementStreak = false;
    
    if (lastPractice == null) {
      currentStreak = 1;
      shouldIncrementStreak = true;
    } else {
      final lastDate = lastPractice.toDate();
      final difference = DateTime(now.year, now.month, now.day)
          .difference(DateTime(lastDate.year, lastDate.month, lastDate.day))
          .inDays;
      
      if (difference == 1) {
        currentStreak++;
        shouldIncrementStreak = true;
      } else if (difference > 1) {
        currentStreak = 1;
        shouldIncrementStreak = true;
      }
      // If difference == 0, they already practiced today, so streak stays the same
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('history')
        .add({
      'poseId': poseId,
      'poseName': poseName,
      'durationSeconds': durationSeconds,
      'timestamp': FieldValue.serverTimestamp(),
    });

    // Calculate Level
    String level = 'Beginner';
    int totalCompleted = (userData['totalPosesCompleted'] ?? 0) + 1;
    if (totalCompleted > 50) {
      level = 'Advanced';
    } else if (totalCompleted > 10) {
      level = 'Intermediate';
    }

    // Calculate Total Minutes
    double additionalMinutes = durationSeconds / 60.0;
    double currentMinutes = (userData['totalMinutesPracticed'] ?? 0.0).toDouble();
    double totalMinutes = currentMinutes + additionalMinutes;

    // Update user profile
    await _firestore.collection('users').doc(user.uid).update({
      'totalPosesCompleted': totalCompleted,
      'currentStreak': currentStreak,
      'lastPracticeDate': FieldValue.serverTimestamp(),
      'userLevel': level,
      'totalMinutesPracticed': totalMinutes,
    });

    // Always send practice completion notification
    NotificationService.sendInternalNotification(
      title: 'Practice Complete! 🧘',
      body: 'You completed $poseName for ${durationSeconds}s. Great job!',
    );

    // Handle Notifications
    final settings = userData['notificationSettings'] as Map<String, dynamic>? ?? {};
    final bool pushEnabled = settings['pushNotifications'] ?? true;
    final bool remindersEnabled = settings['workoutReminders'] ?? true;

    if (pushEnabled) {
      if (level != (userData['userLevel'] ?? 'Beginner')) {
        NotificationService.showLevelUpNotification(level);
        NotificationService.sendInternalNotification(
          title: 'Level Up! 🏆',
          body: 'You have reached the $level level!',
        );
      }
      
      // Time milestone (every 5 hours)
      int oldHours = ((userData['totalMinutesPracticed'] ?? 0.0) / 60.0).floor();
      int newHours = (totalMinutes / 60.0).floor();
      if (newHours > oldHours && newHours % 5 == 0) {
        NotificationService.showTotalTimeMilestone(newHours);
        NotificationService.sendInternalNotification(
          title: 'Time Milestone! ⏱️',
          body: 'You have practiced for a total of $newHours hours!',
        );
      }
      
      if (shouldIncrementStreak) {
        if (currentStreak % 3 == 0 || currentStreak == 1) {
          NotificationService.showStreakMilestone(currentStreak);
          NotificationService.sendInternalNotification(
            title: 'Streak Milestone! 🔥',
            body: 'You reached a $currentStreak day streak!',
          );
        }
      }
      
      if (remindersEnabled) {
        NotificationService.scheduleStreakReminder();
      } else {
        NotificationService.cancelStreakReminder();
      }
    } else {
      NotificationService.cancelStreakReminder();
    }
  }

  Stream<QuerySnapshot> getHistoryStream() {
    final user = _ref.read(authStateProvider).value;
    if (user == null) return const Stream.empty();

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('history')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }
}
