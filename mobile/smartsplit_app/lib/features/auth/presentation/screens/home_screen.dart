import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:smartsplit_app/core/theme/app_colors.dart';
import 'package:smartsplit_app/core/theme/app_spacing.dart';
import 'package:smartsplit_app/core/theme/theme_provider.dart';
import 'package:smartsplit_app/core/utils/format_utils.dart';
import 'package:smartsplit_app/core/widgets/app_ui_components.dart';
import 'package:smartsplit_app/core/widgets/empty_state.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/core/widgets/shimmer_skeleton.dart';
import 'package:smartsplit_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:smartsplit_app/features/balances/presentation/providers/balance_providers.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';
import 'package:smartsplit_app/features/expenses/presentation/providers/expense_providers.dart';
import 'package:smartsplit_app/features/friends/presentation/providers/friend_providers.dart';
import 'package:smartsplit_app/features/payments/domain/entities/payment.dart';
import 'package:smartsplit_app/features/payments/presentation/providers/payment_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final themeMode = ref.watch(themeModeProvider);
    final personalBalance = ref.watch(personalBalanceProvider);
    final recentExpenses = ref.watch(expenseRecentProvider);
    final payments = ref.watch(paymentsListProvider);
    final pendingRequests = ref.watch(pendingFriendRequestsProvider);

    return Scaffold(
      body: authState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(authStateProvider)),
        data: (user) => CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 120,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
                title: Text(
                  '${greetingForTimeOfDay()}, ${(user?.displayName ?? 'there').split(' ').first} 👋',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              actions: [
                pendingRequests.when(
                  data: (requests) => requests.isNotEmpty
                      ? Badge(
                          label: Text('${requests.length}'),
                          child: IconButton(
                            icon: const Icon(Icons.mail_outline),
                            onPressed: () => context.push('/friends/requests'),
                          ),
                        )
                      : const SizedBox.shrink(),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                PopupMenuButton<ThemeMode>(
                  icon: Icon(
                    themeMode == ThemeMode.dark
                        ? Icons.dark_mode
                        : themeMode == ThemeMode.light
                            ? Icons.light_mode
                            : Icons.brightness_auto,
                  ),
                  onSelected: (mode) =>
                      ref.read(themeModeProvider.notifier).setThemeMode(mode),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: ThemeMode.system, child: Text('System')),
                    PopupMenuItem(value: ThemeMode.light, child: Text('Light')),
                    PopupMenuItem(value: ThemeMode.dark, child: Text('Dark')),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () async {
                    await ref.read(authControllerProvider.notifier).logout();
                    ref.invalidate(authStateProvider);
                    if (context.mounted) context.go('/login');
                  },
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.md),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  personalBalance.when(
                    loading: () => const ShimmerCardGrid(),
                    error: (_, __) => GradientStatCard(
                      label: 'Net Balance',
                      value: 'Tap to view',
                      gradient: AppColors.balanceGradient,
                      onTap: () => context.go('/balances'),
                    ),
                    data: (balance) {
                      final currency = balance.currency;
                      final monthlySpend = recentExpenses.valueOrNull?.content
                              .where((e) => _isThisMonth(e.createdAt))
                              .fold<double>(
                                  0, (sum, e) => sum + e.grandTotal) ??
                          0;
                      return Column(
                        children: [
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: AppSpacing.md,
                            crossAxisSpacing: AppSpacing.md,
                            childAspectRatio: 1.6,
                            children: [
                              GradientStatCard(
                                label: 'Net Balance',
                                value: formatCurrency(
                                    balance.netBalance, currency),
                                gradient: AppColors.balanceGradient,
                                icon: Icons.account_balance_wallet_outlined,
                                onTap: () => context.go('/balances'),
                              ),
                              GradientStatCard(
                                label: 'You Owe',
                                value: formatCurrency(balance.totalIOwe, currency),
                                gradient: AppColors.oweGradient,
                                icon: Icons.arrow_upward,
                              ),
                              GradientStatCard(
                                label: 'Owed To You',
                                value: formatCurrency(
                                    balance.totalOwedToMe, currency),
                                gradient: AppColors.owedGradient,
                                icon: Icons.arrow_downward,
                              ),
                              GradientStatCard(
                                label: 'Monthly Spending',
                                value: formatCurrency(monthlySpend, currency),
                                gradient: AppColors.spendingGradient,
                                icon: Icons.calendar_month_outlined,
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SectionHeader(
                    title: 'Quick Actions',
                    actionLabel: null,
                  ),
                  SizedBox(
                    height: 100,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        QuickActionFab(
                          label: 'Expense',
                          icon: Icons.receipt_long,
                          color: AppColors.error,
                          onTap: () => context.push('/expenses/builder'),
                        ),
                        QuickActionFab(
                          label: 'Shop',
                          icon: Icons.store,
                          color: AppColors.success,
                          onTap: () => context.push('/shops/create'),
                        ),
                        QuickActionFab(
                          label: 'Friend',
                          icon: Icons.person_add,
                          color: AppColors.primary,
                          onTap: () => context.push('/friends/send-request'),
                        ),
                        QuickActionFab(
                          label: 'Group',
                          icon: Icons.group_add,
                          color: AppColors.secondary,
                          onTap: () => context.push('/groups/create'),
                        ),
                      ],
                    ),
                  ),
                  SectionHeader(
                    title: 'Recent Expenses',
                    actionLabel: 'See all',
                    onAction: () => context.go('/expenses'),
                  ),
                  recentExpenses.when(
                    loading: () => const ShimmerList(itemCount: 3),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (page) {
                      final items = page.content.take(5).toList();
                      if (items.isEmpty) {
                        return EmptyState(
                          headline: 'No Expenses Yet',
                          description: 'Split your first bill with friends.',
                          icon: Icons.receipt_long_outlined,
                          actionLabel: 'Add Expense',
                          onAction: () => context.push('/expenses/builder'),
                        );
                      }
                      return Column(
                        children: items
                            .map((e) => _ExpenseRow(entry: e))
                            .toList(),
                      );
                    },
                  ),
                  SectionHeader(
                    title: 'Pending Payments',
                    actionLabel: 'History',
                    onAction: () => context.push('/payments'),
                  ),
                  payments.when(
                    loading: () => const ShimmerList(itemCount: 2),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (list) {
                      final pending =
                          list.where((p) => p.isPending).take(5).toList();
                      if (pending.isEmpty) {
                        return const EmptyState(
                          headline: 'Everything is Settled',
                          description: 'No pending payments right now.',
                          icon: Icons.check_circle_outline,
                        );
                      }
                      return Column(
                        children: pending
                            .map((p) => _PaymentRow(payment: p))
                            .toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 80),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isThisMonth(DateTime? date) {
    if (date == null) return false;
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month;
  }
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({required this.entry});

  final ExpenseTimelineEntry entry;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: const Icon(Icons.receipt, size: 20),
        ),
        title: Text(entry.title),
        subtitle: Text(entry.shopName ?? 'Group expense'),
        trailing: Text(
          formatCurrency(entry.grandTotal, entry.currency),
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        onTap: () => context.push('/expenses/${entry.id}'),
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.payment});

  final Payment payment;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.warning.withValues(alpha: 0.2),
          child: const Icon(Icons.payments, color: AppColors.warning, size: 20),
        ),
        title: Text(payment.description ?? 'Payment'),
        subtitle: Text(
          payment.createdAt != null
              ? DateFormat.MMMd().format(payment.createdAt!)
              : payment.status,
        ),
        trailing: Text(
          formatCurrency(payment.remainingAmount, payment.currency),
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.warning,
          ),
        ),
        onTap: () => context.push('/payments/${payment.id}'),
      ),
    );
  }
}
