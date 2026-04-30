import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_screen.dart';
import 'features/home/main_scaffold.dart';
import 'features/home/category_detail_screen.dart';
import 'features/home/pose_details_screen.dart';
import 'features/home/history_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/signup_screen.dart';
import 'features/auth/auth_provider.dart';
import 'features/profile/profile_screen.dart';
import 'features/notifications/notifications_screen.dart';
import 'features/profile/account_settings_screen.dart';
import 'features/profile/notification_settings_screen.dart';
import 'features/profile/privacy_policy_screen.dart';
import 'features/home/favorite_poses_screen.dart';
import 'core/services/notification_service.dart';

import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    await NotificationService.initialize();
  } catch (e) {
    debugPrint('Firebase initialization failed: $e');
  }
  runApp(const ProviderScope(child: MyApp()));
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: authState.when(
      data: (user) => RouterRefreshNotifier(user),
      loading: () => null,
      error: (_, __) => null,
    ),
    redirect: (context, state) {
      final user = authState.valueOrNull;
      final loggingIn = state.matchedLocation == '/login';
      final signingUp = state.matchedLocation == '/signup';

      if (user == null) {
        if (loggingIn || signingUp) return null;
        return '/login';
      }

      if (loggingIn || signingUp) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignUpScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainScaffold(child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/category',
            builder: (context, state) {
              if (state.extra == null) {
                return const Scaffold(body: Center(child: Text('Category not found')));
              }
              final category = Map<String, dynamic>.from(state.extra as Map);
              return CategoryDetailScreen(category: category);
            },
          ),
          GoRoute(
            path: '/pose',
            builder: (context, state) {
              if (state.extra == null) {
                return const Scaffold(body: Center(child: Text('Pose not found')));
              }
              final pose = Map<String, dynamic>.from(state.extra as Map);
              return PoseDetailsScreen(pose: pose);
            },
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/notifications',
            builder: (context, state) => const NotificationsScreen(),
          ),
          GoRoute(
            path: '/history',
            builder: (context, state) => const HistoryScreen(),
          ),
          GoRoute(
            path: '/favorites',
            builder: (context, state) => const FavoritePosesScreen(),
          ),
          GoRoute(
            path: '/account-settings',
            builder: (context, state) => const AccountSettingsScreen(),
          ),
          GoRoute(
            path: '/notification-settings',
            builder: (context, state) => const NotificationSettingsScreen(),
          ),
          GoRoute(
            path: '/privacy-policy',
            builder: (context, state) => const PrivacyPolicyScreen(),
          ),
        ],
      ),
    ],
  );
});

class RouterRefreshNotifier extends ChangeNotifier {
  RouterRefreshNotifier(dynamic user) {
    notifyListeners();
  }
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'YogaFit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
