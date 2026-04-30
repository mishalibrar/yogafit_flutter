import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/pose_card.dart';
import 'home_provider.dart';

final categoryPosesProvider = FutureProvider.family<List<dynamic>, ({int id, String level})>((ref, arg) async {
  final apiService = ref.watch(yogaApiServiceProvider);
  final data = await apiService.getCategoryById(arg.id, level: arg.level.toLowerCase());
  return data['poses'] ?? [];
});

class CategoryDetailScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> category;

  const CategoryDetailScreen({super.key, required this.category});

  @override
  ConsumerState<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends ConsumerState<CategoryDetailScreen> {
  String selectedDifficulty = 'Beginner';
  final List<String> difficulties = ['Beginner', 'Intermediate', 'Expert'];

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final categoryId = int.tryParse(category['id'].toString()) ?? 1;
    final posesAsync = ref.watch(categoryPosesProvider((id: categoryId, level: selectedDifficulty)));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            floating: false,
            pinned: true,
            leading: IconButton(
              icon: const Icon(LucideIcons.arrowLeft, color: AppColors.textPrimary),
            onPressed: () => context.pop(),
            ),
            backgroundColor: AppColors.background,
            flexibleSpace: FlexibleSpaceBar(
              background: Padding(
                padding: const EdgeInsets.only(top: 60, left: 20, right: 20, bottom: 20),
                child: Hero(
                  tag: 'category_${category['id']}',
                    child: Image.network(
                      category['image'] ?? '',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.category, color: AppColors.primary, size: 100),
                    ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category['category_name'] ?? '',
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    category['category_description'] ?? '',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  // Difficulty Filters
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: difficulties.map((level) {
                      final isSelected = selectedDifficulty == level;
                      return GestureDetector(
                        onTap: () => setState(() => selectedDifficulty = level),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : Colors.transparent,
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(color: AppColors.primary),
                          ),
                          child: Text(
                            level,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: isSelected ? AppColors.white : AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  // List of Poses
                  posesAsync.when(
                    data: (poses) => poses.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: Center(
                                child: Text('No poses found for $selectedDifficulty level.')),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: poses.length,
                            itemBuilder: (context, index) => PoseCard(
                              pose: poses[index],
                              onTap: () => context.push('/pose', extra: poses[index]),
                            ),
                          ),
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                    ),
                    error: (err, stack) => Center(child: Text('Error: $err')),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
