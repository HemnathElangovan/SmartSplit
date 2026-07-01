import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:smartsplit_app/features/auth/presentation/screens/change_password_screen.dart';
import 'package:smartsplit_app/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:smartsplit_app/features/auth/presentation/screens/home_screen.dart';
import 'package:smartsplit_app/features/auth/presentation/screens/login_screen.dart';
import 'package:smartsplit_app/features/auth/presentation/screens/register_screen.dart';
import 'package:smartsplit_app/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:smartsplit_app/features/auth/presentation/screens/splash_screen.dart';
import 'package:smartsplit_app/features/expenses/presentation/screens/expense_builder_screen.dart';
import 'package:smartsplit_app/features/expenses/presentation/screens/expense_detail_screen.dart';
import 'package:smartsplit_app/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:smartsplit_app/features/expenses/presentation/screens/expense_history_screen.dart';
import 'package:smartsplit_app/features/expenses/presentation/screens/expense_timeline_screen.dart';
import 'package:smartsplit_app/features/expenses/presentation/screens/expenses_dashboard_screen.dart';
import 'package:smartsplit_app/features/expenses/presentation/screens/expenses_list_screen.dart';
import 'package:smartsplit_app/features/balances/presentation/screens/balances_dashboard_screen.dart';
import 'package:smartsplit_app/features/balances/presentation/screens/friend_balance_screen.dart';
import 'package:smartsplit_app/features/balances/presentation/screens/group_balance_screen.dart';
import 'package:smartsplit_app/features/friends/presentation/screens/friend_profile_screen.dart';
import 'package:smartsplit_app/features/friends/presentation/screens/friends_list_screen.dart';
import 'package:smartsplit_app/features/friends/presentation/screens/friends_search_screen.dart';
import 'package:smartsplit_app/features/friends/presentation/screens/pending_requests_screen.dart';
import 'package:smartsplit_app/features/friends/presentation/screens/send_friend_request_screen.dart';
import 'package:smartsplit_app/features/groups/presentation/screens/create_group_screen.dart';
import 'package:smartsplit_app/features/groups/presentation/screens/group_details_screen.dart';
import 'package:smartsplit_app/features/groups/presentation/screens/group_invitations_screen.dart';
import 'package:smartsplit_app/features/groups/presentation/screens/group_members_screen.dart';
import 'package:smartsplit_app/features/groups/presentation/screens/groups_dashboard_screen.dart';
import 'package:smartsplit_app/features/shops/presentation/screens/shop_details_screen.dart';
import 'package:smartsplit_app/features/shops/presentation/screens/shop_form_screen.dart';
import 'package:smartsplit_app/features/shops/presentation/screens/shop_menu_screen.dart';
import 'package:smartsplit_app/features/shops/presentation/screens/shops_list_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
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
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(
        path: '/forgot-password',
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (_, state) => ResetPasswordScreen(
          token: state.uri.queryParameters['token'],
        ),
      ),
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
      GoRoute(
        path: '/balances',
        builder: (_, __) => const BalancesDashboardScreen(),
      ),
      GoRoute(
        path: '/balances/friends/:userId',
        builder: (_, state) => FriendBalanceScreen(
          friendUserId: state.pathParameters['userId']!,
        ),
      ),
      GoRoute(
        path: '/balances/groups/:groupId',
        builder: (_, state) => GroupBalanceScreen(
          groupId: state.pathParameters['groupId']!,
        ),
      ),
      GoRoute(
        path: '/change-password',
        builder: (_, __) => const ChangePasswordScreen(),
      ),
      GoRoute(path: '/friends', builder: (_, __) => const FriendsListScreen()),
      GoRoute(
        path: '/friends/search',
        builder: (_, __) => const FriendsSearchScreen(),
      ),
      GoRoute(
        path: '/friends/requests',
        builder: (_, __) => const PendingRequestsScreen(),
      ),
      GoRoute(
        path: '/friends/send-request',
        builder: (_, __) => const SendFriendRequestScreen(),
      ),
      GoRoute(
        path: '/friends/:userId',
        builder: (_, state) => FriendProfileScreen(
          friendUserId: state.pathParameters['userId']!,
        ),
      ),
      GoRoute(path: '/groups', builder: (_, __) => const GroupsDashboardScreen()),
      GoRoute(
        path: '/groups/create',
        builder: (_, __) => const CreateGroupScreen(),
      ),
      GoRoute(
        path: '/groups/invitations',
        builder: (_, __) => const GroupInvitationsScreen(),
      ),
      GoRoute(
        path: '/groups/:id',
        builder: (_, state) => GroupDetailsScreen(
          groupId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/groups/:id/members',
        builder: (_, state) => GroupMembersScreen(
          groupId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(path: '/shops', builder: (_, __) => const ShopsListScreen()),
      GoRoute(
        path: '/shops/create',
        builder: (_, __) => const ShopFormScreen(),
      ),
      GoRoute(
        path: '/shops/:id',
        builder: (_, state) => ShopDetailsScreen(
          shopId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/shops/:id/edit',
        builder: (_, state) => ShopFormScreen(
          shopId: state.pathParameters['id'],
        ),
      ),
      GoRoute(
        path: '/shops/:id/menu',
        builder: (_, state) => ShopMenuScreen(
          shopId: state.pathParameters['id']!,
          selectionMode: state.uri.queryParameters['mode'] == 'select',
        ),
      ),
      GoRoute(
        path: '/expenses',
        builder: (_, __) => const ExpensesDashboardScreen(),
      ),
      GoRoute(
        path: '/expenses/list',
        builder: (_, __) => const ExpensesListScreen(),
      ),
      GoRoute(
        path: '/expenses/history',
        builder: (_, __) => const ExpenseHistoryScreen(),
      ),
      GoRoute(
        path: '/expenses/timeline',
        builder: (_, __) => const ExpenseTimelineScreen(),
      ),
      GoRoute(
        path: '/expenses/recent',
        builder: (_, __) => const ExpenseTimelineScreen(recentOnly: true),
      ),
      GoRoute(
        path: '/expenses/builder',
        builder: (_, __) => const ExpenseBuilderScreen(),
      ),
      GoRoute(
        path: '/expenses/create',
        builder: (_, __) => const ExpenseFormScreen(),
      ),
      GoRoute(
        path: '/expenses/:id',
        builder: (_, state) => ExpenseDetailScreen(
          expenseId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/expenses/:id/edit',
        builder: (_, state) => ExpenseFormScreen(
          expenseId: state.pathParameters['id'],
        ),
      ),
    ],
  );
});
