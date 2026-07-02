import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/theme/app_colors.dart';
import 'package:smartsplit_app/core/theme/app_spacing.dart';
import 'package:smartsplit_app/core/widgets/app_ui_components.dart';
import 'package:smartsplit_app/core/widgets/empty_state.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/core/widgets/shimmer_skeleton.dart';
import 'package:smartsplit_app/features/balances/presentation/providers/balance_providers.dart';
import 'package:smartsplit_app/features/balances/presentation/widgets/balance_card.dart';
import 'package:smartsplit_app/features/groups/presentation/providers/group_providers.dart';

class BalancesDashboardScreen extends ConsumerWidget {
  const BalancesDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personalAsync = ref.watch(personalBalanceProvider);
    final friendsAsync = ref.watch(friendBalancesProvider);
    final groupsAsync = ref.watch(groupsListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Balances')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(personalBalanceProvider);
          ref.invalidate(friendBalancesProvider);
          ref.invalidate(groupsListProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            personalAsync.when(
              loading: () => const ShimmerBox(height: 120, borderRadius: AppSpacing.radiusLg),
              error: (_, __) => GradientStatCard(
                label: 'Personal Balance',
                value: 'Unavailable',
                gradient: AppColors.balanceGradient,
              ),
              data: (balance) => PersonalBalanceCard(balance: balance),
            ),
            const SizedBox(height: AppSpacing.lg),
            SectionHeader(title: 'Friend Balances'),
            AsyncValueWidget(
              value: friendsAsync,
              onRetry: () => ref.invalidate(friendBalancesProvider),
              data: (friends) {
                if (friends.isEmpty) {
                  return const EmptyState(
                    headline: 'All Settled',
                    description: 'You and your friends are even.',
                    icon: Icons.people_outline,
                  );
                }
                return Column(
                  children: friends.map((friend) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: FriendBalanceTile(
                        balance: friend,
                        onTap: () => context.push(
                          '/balances/friends/${friend.friendUserId}',
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            SectionHeader(title: 'Group Balances'),
            AsyncValueWidget(
              value: groupsAsync,
              onRetry: () => ref.invalidate(groupsListProvider),
              data: (page) {
                if (page.content.isEmpty) {
                  return const EmptyState(
                    headline: 'No Groups',
                    description: 'Join a group to see balances.',
                    icon: Icons.groups_outlined,
                  );
                }
                return Column(
                  children: page.content.map((group) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                AppColors.secondary.withValues(alpha: 0.15),
                            child: Text(
                              group.name.isNotEmpty
                                  ? group.name[0].toUpperCase()
                                  : 'G',
                              style: const TextStyle(color: AppColors.secondary),
                            ),
                          ),
                          title: Text(group.name),
                          subtitle: Text('${group.memberCount} members'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.handshake_outlined),
                                tooltip: 'Settle',
                                onPressed: () => context.push(
                                  '/groups/${group.id}/settlement',
                                ),
                              ),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                          onTap: () =>
                              context.push('/balances/groups/${group.id}'),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
