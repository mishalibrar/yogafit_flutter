import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/yoga_api_service.dart';

final yogaApiServiceProvider = Provider((ref) => YogaApiService());

final categoriesProvider = FutureProvider<List<dynamic>>((ref) async {
  final apiService = ref.watch(yogaApiServiceProvider);
  final data = await apiService.getAllCategories();
  
  return data.map((cat) {
    final Map<String, dynamic> categoryMap = Map<String, dynamic>.from(cat as Map);
    String? imageUrl;
    if (categoryMap['poses'] != null && (categoryMap['poses'] as List).isNotEmpty) {
      imageUrl = categoryMap['poses'][0]['url_png'];
    }
    return {
      ...categoryMap,
      'image': imageUrl ?? 'https://via.placeholder.com/300x200.png?text=Yoga+Pose',
    };
  }).toList();
});
