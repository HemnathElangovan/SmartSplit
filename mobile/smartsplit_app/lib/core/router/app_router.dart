import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/router/app_routes.dart';
import 'package:smartsplit_app/features/auth/presentation/providers/auth_providers.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      final isLoading = authState.isLoading;
      final user = authState.valueOrNull;
      final isAuth = user != null;
      final path = state.matchedLocation;

      if (isLoading) return '/splash';

      const publicRoutes = [
        '/login',
        '/register',
        '/forgot-password',
        '/reset-password',
      ];
      if (!isAuth && !publicRoutes.contains(path) && path != '/splash') {
        return '/login';
      }
      if (isAuth &&
          (path == '/login' || path == '/register' || path == '/splash')) {
        return '/home';
      }
      if (path == '/splash') {
        return isAuth ? '/home' : '/login';
      }
      return null;
    },
    routes: buildAppRoutes(),
  );
});
