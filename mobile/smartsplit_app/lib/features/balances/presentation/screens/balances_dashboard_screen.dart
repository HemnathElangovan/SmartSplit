import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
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
          padding: const EdgeInsets.all(16),
          children: [
            AsyncValueWidget(
              value: personalAsync,
              onRetry: () => ref.invalidate(personalBalanceProvider),
              data: (balance) => PersonalBalanceCard(balance: balance),
            ),
            const SizedBox(height: 24),
            Text(
              'Friend Balances',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            AsyncValueWidget(
              value: friendsAsync,
              onRetry: () => ref.invalidate(friendBalancesProvider),
              data: (friends) {
                if (friends.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: EmptyView(
                        message: 'All settled up with friends!',
                        icon: Icons.people_outline,
                      ),
                    ),
                  );
                }
                return Column(
                  children: friends.map((friend) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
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
            const SizedBox(height: 24),
            Text(
              'Group Balances',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            AsyncValueWidget(
              value: groupsAsync,
              onRetry: () => ref.invalidate(groupsListProvider),
              data: (page) {
                if (page.content.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: EmptyView(
                        message: 'Join a group to see balances.',
                        icon: Icons.groups_outlined,
                      ),
                    ),
                  );
                }
                return Column(
                  children: page.content.map((group) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        child: ListTile(
                          leading: const Icon(Icons.groups_outlined),
                          title: Text(group.name),
                          subtitle: Text('${group.memberCount} members'),
                          trailing: const Icon(Icons.chevron_right),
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
