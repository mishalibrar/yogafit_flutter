import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/custom_bottom_nav.dart';

final navigationIndexProvider = StateProvider<int>((ref) => 0);

class MainScaffold extends ConsumerWidget {
  final Widget child;

  const MainScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint('BUILD: MainScaffold');
    final currentIndex = ref.watch(navigationIndexProvider);

    final String location = GoRouterState.of(context).matchedLocation;
    // Explicitly show only on home and profile root paths
    final bool showBottomBar = location == '/' || location == '/profile';

    return Scaffold(
      body: Stack(
        children: [
          child,
          if (showBottomBar)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: CustomBottomNav(
                currentIndex: currentIndex,
                onTap: (index) {
                  ref.read(navigationIndexProvider.notifier).state = index;
                  if (index == 0) {
                    context.go('/');
                  } else if (index == 1) {
                    context.go('/profile');
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}
