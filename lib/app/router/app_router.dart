import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/daily_accountability/presentation/screens/today_screen.dart';
import '../../features/design_showcase/design_showcase_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/onboarding/presentation/providers/onboarding_providers.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/progress/presentation/screens/progress_screen.dart';
import '../../features/resolutions/presentation/screens/create_resolution_wizard_screen.dart';
import '../../features/resolutions/presentation/screens/resolution_detail_screen.dart';
import '../../features/resolutions/presentation/screens/resolution_list_screen.dart';
import '../../features/shell/presentation/widgets/glass_bottom_nav_bar.dart';

abstract final class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String resolutions = '/resolutions';
  static const String today = '/today';
  static const String progress = '/progress';
  static const String profile = '/profile';
  static const String createResolution = '/resolutions/create';
  static const String designShowcase = '/design-showcase';

  static final RegExp _validIdPattern = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

  static bool isValidResolutionId(String? id) =>
      id != null && _validIdPattern.hasMatch(id);

  static String resolutionDetail(String id) => '/resolutions/$id';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshListenable();
  ref.listen<bool>(onboardingCompletedProvider, (_, _) {
    refreshNotifier.notify();
  });

  final initialCompleted = ref.read(onboardingCompletedProvider);
  final router = GoRouter(
    initialLocation: initialCompleted ? AppRoutes.today : AppRoutes.onboarding,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final isOnboarded = ref.read(onboardingCompletedProvider);
      final onOnboarding = state.matchedLocation == AppRoutes.onboarding;
      if (!isOnboarded && !onOnboarding) {
        return AppRoutes.onboarding;
      }
      if (isOnboarded && onOnboarding) {
        return AppRoutes.today;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _AppNavigationShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: 'home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.resolutions,
                name: 'goals',
                builder: (context, state) => const ResolutionListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.today,
                name: 'today',
                builder: (context, state) => const TodayScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.progress,
                name: 'progress',
                builder: (context, state) => const ProgressScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: 'profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.createResolution,
        name: 'createResolution',
        builder: (context, state) => const CreateResolutionWizardScreen(),
      ),
      GoRoute(
        path: '/resolutions/:id',
        name: 'resolutionDetail',
        redirect: (context, state) {
          final id = state.pathParameters['id'];
          return AppRoutes.isValidResolutionId(id)
              ? null
              : AppRoutes.resolutions;
        },
        builder: (context, state) =>
            ResolutionDetailScreen(resolutionId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.designShowcase,
        name: 'designShowcase',
        builder: (context, state) => const DesignShowcaseScreen(),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refreshNotifier.dispose();
  });
  return router;
});

final class _RouterRefreshListenable extends ChangeNotifier {
  void notify() => notifyListeners();
}

class _AppNavigationShell extends StatelessWidget {
  const _AppNavigationShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const List<GlassNavDestination> _destinations = [
    GlassNavDestination(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    GlassNavDestination(
      label: 'Goals',
      icon: Icons.flag_outlined,
      selectedIcon: Icons.flag_rounded,
    ),
    GlassNavDestination(
      label: 'Today',
      icon: Icons.today_outlined,
      selectedIcon: Icons.today_rounded,
    ),
    GlassNavDestination(
      label: 'Progress',
      icon: Icons.insights_outlined,
      selectedIcon: Icons.insights_rounded,
    ),
    GlassNavDestination(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: GlassBottomNavBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: _destinations,
      ),
    );
  }
}
