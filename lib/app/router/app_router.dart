import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/design_showcase/design_showcase_screen.dart';
import '../../features/resolutions/presentation/screens/create_resolution_wizard_screen.dart';
import '../../features/resolutions/presentation/screens/resolution_detail_screen.dart';
import '../../features/resolutions/presentation/screens/resolution_list_screen.dart';

abstract final class AppRoutes {
  static const String resolutions = '/resolutions';
  static const String createResolution = '/resolutions/create';
  static const String designShowcase = '/design-showcase';

  static final RegExp _validIdPattern = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

  static bool isValidResolutionId(String? id) =>
      id != null && _validIdPattern.hasMatch(id);

  static String resolutionDetail(String id) => '/resolutions/$id';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.resolutions,
    routes: [
      GoRoute(
        path: AppRoutes.resolutions,
        name: 'resolutions',
        builder: (context, state) => const ResolutionListScreen(),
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
});
