import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import 'home_provider.dart';
import 'history_provider.dart';
import 'favorites_provider.dart';

class PoseDetailsScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> pose;

  const PoseDetailsScreen({super.key, required this.pose});

  @override
  ConsumerState<PoseDetailsScreen> createState() => _PoseDetailsScreenState();
}

class _PoseDetailsScreenState extends ConsumerState<PoseDetailsScreen> {
  late Map<String, dynamic> _poseDetails;
  bool _isLoadingDetails = false;
  int _practiceTime = 0;
  Timer? _timer;
  bool _isPracticing = false;

  @override
  void initState() {
    super.initState();
    _poseDetails = widget.pose;
    if (_poseDetails['pose_description'] == null) {
      _fetchFullDetails();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchFullDetails() async {
    setState(() => _isLoadingDetails = true);
    try {
      final apiService = ref.read(yogaApiServiceProvider);
      final id = int.tryParse(_poseDetails['id'].toString()) ?? 1;
      final fullPose = await apiService.getPoseById(id);
      if (mounted) {
        setState(() {
          _poseDetails = fullPose;
          _isLoadingDetails = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingDetails = false);
      }
    }
  }

  void _togglePractice() {
    setState(() {
      if (_isPracticing) {
        _timer?.cancel();
        _isPracticing = false;
      } else {
        _isPracticing = true;
        _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
          setState(() {
            _practiceTime++;
          });
        });
      }
    });
  }

  Future<void> _completeExercise() async {
    _timer?.cancel();
    setState(() => _isPracticing = false);

    if (_practiceTime < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Practice for at least 5 seconds to save record.')),
      );
      return;
    }

    try {
      await ref.read(historyProvider).addExerciseRecord(
            poseId: int.tryParse(_poseDetails['id'].toString()) ?? 0,
            poseName: _poseDetails['english_name'] ?? 'Unknown Pose',
            durationSeconds: _practiceTime,
          );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Great job! Practice record saved.'),
            backgroundColor: Colors.green,
          ),
        );
        setState(() {
          _practiceTime = 0;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save record: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final poseId = int.tryParse(_poseDetails['id'].toString()) ?? 0;
    final isFavorite = ref.watch(isFavoriteProvider(poseId)).value ?? false;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : AppColors.textPrimary,
            ),
            onPressed: () => ref.read(favoritesProvider).toggleFavorite(_poseDetails),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 250,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Image.network(
                    _poseDetails['url_png'] ?? '',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.spa, color: AppColors.primary, size: 80),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            Text(
              _poseDetails['english_name'] ?? '',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28),
            ),
            Text(
              _poseDetails['sanskrit_name'] ?? '',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.primary,
                    fontStyle: FontStyle.italic,
                  ),
            ),
            const SizedBox(height: 20),
            
            // Practice Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Practice Mode',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text(
                            'Duration: ${_practiceTime ~/ 60}:${(_practiceTime % 60).toString().padLeft(2, '0')}',
                            style: const TextStyle(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: _togglePractice,
                            icon: Icon(
                              _isPracticing ? LucideIcons.pause : LucideIcons.play,
                              color: AppColors.primary,
                            ),
                          ),
                          if (_practiceTime > 0)
                            IconButton(
                              onPressed: _completeExercise,
                              icon: const Icon(LucideIcons.checkCircle, color: Colors.green),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            if (_isLoadingDetails)
              const Center(child: CircularProgressIndicator(color: AppColors.primary))
            else ...[
              _buildInfoSection(
                context, 
                'Description', 
                _poseDetails['pose_description'] ?? _poseDetails['pose_benefits'] ?? 'N/A'
              ),
              const SizedBox(height: 20),
              if (_poseDetails['pose_description'] != null) // Only show benefits if we have a separate description
                _buildInfoSection(context, 'Benefits', _poseDetails['pose_benefits'] ?? 'N/A'),
              const SizedBox(height: 20),
              _buildInfoSection(context, 'Translation', _poseDetails['translation_name'] ?? 'N/A'),
            ],
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context, String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6),
        ),
      ],
    );
  }
}
