import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/yoga_glass_card.dart';
import 'home_provider.dart';
import '../auth/auth_provider.dart';
import '../notifications/notifications_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final userProfileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      userProfileAsync.when(
                        data: (profile) => Text(
                          'Hello, ${profile?['username'] ?? 'Yogi'} 👋',
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                fontSize: 22,
                              ),
                        ),
                        loading: () => Text(
                          'Hello, Yogi 👋',
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                fontSize: 22,
                              ),
                        ),
                        error: (_, __) => Text(
                          'Hello, Yogi 👋',
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                fontSize: 22,
                              ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Ready for your yoga practice today?',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () => context.push('/notifications'),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ref.watch(unreadNotificationsCountProvider).when(
                            data: (count) => Badge(
                              label: count > 0 ? Text(count.toString()) : null,
                              isLabelVisible: count > 0,
                              child: const Icon(LucideIcons.bell, color: AppColors.textPrimary),
                            ),
                            loading: () => const Icon(LucideIcons.bell, color: AppColors.textPrimary),
                            error: (_, __) => const Icon(LucideIcons.bell, color: AppColors.textPrimary),
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              // Categories List
              Text(
                'Categories',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: categoriesAsync.when(
                  data: (categories) {
                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 100),
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final description = category['category_description'] ?? '';
                        final shortDesc = description.length > 80
                            ? '${description.substring(0, 80)}...'
                            : description;

                        // Use a variety of gradients
                        final gradients = [
                          [const Color(0xFF9C6ADE), const Color(0xFFC8A2C8)],
                          [const Color(0xFF6A8ADE), const Color(0xFF8AC8C8)],
                          [const Color(0xFFDE6A6A), const Color(0xFFC8A2A2)],
                          [const Color(0xFF6ADE8A), const Color(0xFFA2C8A2)],
                        ];

                        return YogaGlassCard(
                          title: category['category_name'] ?? 'Yoga',
                          subtitle: shortDesc,
                          image: category['image'],
                          gradient: gradients[index % gradients.length],
                          onPress: () => context.push('/category', extra: category),
                        );
                      },
                    );
                  },
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                  error: (err, stack) => Center(
                    child: Text('Error loading categories: $err'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
