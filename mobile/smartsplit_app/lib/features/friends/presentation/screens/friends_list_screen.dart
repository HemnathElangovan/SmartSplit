import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/theme/app_colors.dart';
import 'package:smartsplit_app/core/theme/app_spacing.dart';
import 'package:smartsplit_app/core/utils/format_utils.dart';
import 'package:smartsplit_app/core/widgets/app_ui_components.dart';
import 'package:smartsplit_app/core/widgets/empty_state.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/balances/domain/entities/balance.dart';
import 'package:smartsplit_app/features/balances/presentation/providers/balance_providers.dart';
import 'package:smartsplit_app/features/friends/domain/entities/friend.dart';
import 'package:smartsplit_app/features/friends/presentation/providers/friend_providers.dart';

class FriendsListScreen extends ConsumerWidget {
  const FriendsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final friendsAsync = ref.watch(friendsListProvider);
    final friendBalances = ref.watch(friendBalancesProvider);
    final pendingAsync = ref.watch(pendingFriendRequestsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Friends'),
        actions: [
          pendingAsync.when(
            data: (requests) => requests.isNotEmpty
                ? Badge(
                    label: Text('${requests.length}'),
                    child: IconButton(
                      icon: const Icon(Icons.mail_outline),
                      onPressed: () => context.push('/friends/requests'),
                    ),
                  )
                : IconButton(
                    icon: const Icon(Icons.mail_outline),
                    onPressed: () => context.push('/friends/requests'),
                  ),
            loading: () => IconButton(
              icon: const Icon(Icons.mail_outline),
              onPressed: () => context.push('/friends/requests'),
            ),
            error: (_, __) => IconButton(
              icon: const Icon(Icons.mail_outline),
              onPressed: () => context.push('/friends/requests'),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/friends/send-request'),
        icon: const Icon(Icons.person_add),
        label: const Text('Add Friend'),
      ),
      body: AsyncValueWidget(
        value: friendsAsync,
        onRetry: () => ref.invalidate(friendsListProvider),
        data: (page) {
          if (page.content.isEmpty) {
            return EmptyState(
              headline: 'No Friends Yet',
              description: 'Add your first friend to start splitting expenses.',
              icon: Icons.people_outline,
              actionLabel: 'Add Friend',
              onAction: () => context.push('/friends/send-request'),
            );
          }
          final balanceMap = friendBalances.valueOrNull
                  ?.fold<Map<String, FriendBalance>>({}, (map, b) {
                map[b.friendUserId] = b;
                return map;
              }) ??
              {};

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(friendsListProvider);
              ref.invalidate(friendBalancesProvider);
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: page.content.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final friend = page.content[index];
                final balance = balanceMap[friend.friendUserId];
                return _FriendCard(friend: friend, balance: balance);
              },
            ),
          );
        },
      ),
    );
  }
}

class _FriendCard extends StatelessWidget {
  const _FriendCard({required this.friend, this.balance});

  final Friend friend;
  final FriendBalance? balance;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        onTap: () => context.push('/friends/${friend.friendUserId}'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              UserAvatar(name: friend.displayName, radius: 26),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      friend.displayName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (friend.email != null)
                      Text(
                        friend.email!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              if (balance != null && balance!.balance > 0)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatCurrency(balance!.balance, balance!.currency),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: balance!.owesMe
                            ? AppColors.success
                            : AppColors.error,
                      ),
                    ),
                    Text(
                      balance!.owesMe ? 'owes you' : 'you owe',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                )
              else
                const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
