import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/router/app_shell.dart';
import 'package:smartsplit_app/features/auth/presentation/screens/change_password_screen.dart';
import 'package:smartsplit_app/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:smartsplit_app/features/auth/presentation/screens/home_screen.dart';
import 'package:smartsplit_app/features/auth/presentation/screens/login_screen.dart';
import 'package:smartsplit_app/features/auth/presentation/screens/register_screen.dart';
import 'package:smartsplit_app/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:smartsplit_app/features/auth/presentation/screens/splash_screen.dart';
import 'package:smartsplit_app/features/balances/presentation/screens/balances_dashboard_screen.dart';
import 'package:smartsplit_app/features/balances/presentation/screens/friend_balance_screen.dart';
import 'package:smartsplit_app/features/balances/presentation/screens/group_balance_screen.dart';
import 'package:smartsplit_app/features/expenses/presentation/screens/expense_builder_screen.dart';
import 'package:smartsplit_app/features/expenses/presentation/screens/expense_detail_screen.dart';
import 'package:smartsplit_app/features/expenses/presentation/screens/expense_form_screen.dart';
import 'package:smartsplit_app/features/expenses/presentation/screens/expense_history_screen.dart';
import 'package:smartsplit_app/features/expenses/presentation/screens/expense_timeline_screen.dart';
import 'package:smartsplit_app/features/expenses/presentation/screens/expenses_dashboard_screen.dart';
import 'package:smartsplit_app/features/expenses/presentation/screens/expenses_list_screen.dart';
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
import 'package:smartsplit_app/features/payments/presentation/screens/ledger_screen.dart';
import 'package:smartsplit_app/features/payments/presentation/screens/payment_detail_screen.dart';
import 'package:smartsplit_app/features/payments/presentation/screens/payment_history_screen.dart';
import 'package:smartsplit_app/features/payments/presentation/screens/settlement_receipt_screen.dart';
import 'package:smartsplit_app/features/settlements/presentation/screens/settlement_screen.dart';
import 'package:smartsplit_app/features/shops/presentation/providers/menu_providers.dart';
import 'package:smartsplit_app/features/shops/presentation/screens/menu_item_form_screen.dart';
import 'package:smartsplit_app/features/shops/presentation/screens/shop_details_screen.dart';
import 'package:smartsplit_app/features/shops/presentation/screens/shop_form_screen.dart';
import 'package:smartsplit_app/features/shops/presentation/screens/shop_menu_screen.dart';
import 'package:smartsplit_app/features/shops/presentation/screens/shops_list_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

List<RouteBase> _shellRoutes() {
  return [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (_, __) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/friends',
              builder: (_, __) => const FriendsListScreen(),
              routes: [
                GoRoute(
                  path: 'search',
                  builder: (_, __) => const FriendsSearchScreen(),
                ),
                GoRoute(
                  path: 'requests',
                  builder: (_, __) => const PendingRequestsScreen(),
                ),
                GoRoute(
                  path: 'send-request',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (_, __) => const SendFriendRequestScreen(),
                ),
                GoRoute(
                  path: ':userId',
                  builder: (_, state) => FriendProfileScreen(
                    friendUserId: state.pathParameters['userId']!,
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/groups',
              builder: (_, __) => const GroupsDashboardScreen(),
              routes: [
                GoRoute(
                  path: 'create',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (_, __) => const CreateGroupScreen(),
                ),
                GoRoute(
                  path: 'invitations',
                  builder: (_, __) => const GroupInvitationsScreen(),
                ),
                GoRoute(
                  path: ':id',
                  builder: (_, state) => GroupDetailsScreen(
                    groupId: state.pathParameters['id']!,
                  ),
                  routes: [
                    GoRoute(
                      path: 'members',
                      builder: (_, state) => GroupMembersScreen(
                        groupId: state.pathParameters['id']!,
                      ),
                    ),
                    GoRoute(
                      path: 'settlement',
                      builder: (_, state) => SettlementScreen(
                        groupId: state.pathParameters['id']!,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/shops',
              builder: (_, __) => const ShopsListScreen(),
              routes: [
                GoRoute(
                  path: 'create',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (_, __) => const ShopFormScreen(),
                ),
                GoRoute(
                  path: ':id',
                  builder: (_, state) => ShopDetailsScreen(
                    shopId: state.pathParameters['id']!,
                  ),
                  routes: [
                    GoRoute(
                      path: 'edit',
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (_, state) => ShopFormScreen(
                        shopId: state.pathParameters['id'],
                      ),
                    ),
                    GoRoute(
                      path: 'menu',
                      routes: [
                        GoRoute(
                          path: 'items/create',
                          parentNavigatorKey: rootNavigatorKey,
                          builder: (_, state) => MenuItemFormScreen(
                            shopId: state.pathParameters['id']!,
                          ),
                        ),
                        GoRoute(
                          path: 'items/:itemId/edit',
                          parentNavigatorKey: rootNavigatorKey,
                          builder: (_, state) {
                            final extra = state.extra;
                            return MenuItemFormScreen(
                              shopId: state.pathParameters['id']!,
                              menuItemId: state.pathParameters['itemId'],
                              initialItem:
                                  extra is MenuItemWithCategory ? extra.item : null,
                              initialCategoryName: extra is MenuItemWithCategory
                                  ? extra.categoryName
                                  : null,
                            );
                          },
                        ),
                      ],
                      builder: (_, state) => ShopMenuScreen(
                        shopId: state.pathParameters['id']!,
                        selectionMode:
                            state.uri.queryParameters['mode'] == 'select',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/expenses',
              builder: (_, __) => const ExpensesDashboardScreen(),
              routes: [
                GoRoute(
                  path: 'list',
                  builder: (_, __) => const ExpensesListScreen(),
                ),
                GoRoute(
                  path: 'history',
                  builder: (_, __) => const ExpenseHistoryScreen(),
                ),
                GoRoute(
                  path: 'timeline',
                  builder: (_, __) => const ExpenseTimelineScreen(),
                ),
                GoRoute(
                  path: 'recent',
                  builder: (_, __) =>
                      const ExpenseTimelineScreen(recentOnly: true),
                ),
                GoRoute(
                  path: ':id',
                  builder: (_, state) => ExpenseDetailScreen(
                    expenseId: state.pathParameters['id']!,
                  ),
                  routes: [
                    GoRoute(
                      path: 'edit',
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (_, state) => ExpenseFormScreen(
                        expenseId: state.pathParameters['id'],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/balances',
              builder: (_, __) => const BalancesDashboardScreen(),
              routes: [
                GoRoute(
                  path: 'friends/:userId',
                  builder: (_, state) => FriendBalanceScreen(
                    friendUserId: state.pathParameters['userId']!,
                  ),
                ),
                GoRoute(
                  path: 'groups/:groupId',
                  builder: (_, state) => GroupBalanceScreen(
                    groupId: state.pathParameters['groupId']!,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ];
}

List<RouteBase> _rootOverlayRoutes() {
  return [
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/expenses/builder',
      builder: (_, __) => const ExpenseBuilderScreen(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/expenses/create',
      redirect: (_, __) => '/expenses/builder',
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/change-password',
      builder: (_, __) => const ChangePasswordScreen(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/payments',
      builder: (_, __) => const PaymentHistoryScreen(),
      routes: [
        GoRoute(
          path: 'ledger',
          builder: (_, __) => const LedgerScreen(),
        ),
        GoRoute(
          path: ':id',
          builder: (_, state) => PaymentDetailScreen(
            paymentId: state.pathParameters['id']!,
          ),
          routes: [
            GoRoute(
              path: 'receipt',
              builder: (_, state) => SettlementReceiptScreen(
                paymentId: state.pathParameters['id']!,
              ),
            ),
          ],
        ),
      ],
    ),
  ];
}

List<RouteBase> buildAppRoutes() {
  return [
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
    ..._shellRoutes(),
    ..._rootOverlayRoutes(),
  ];
}
