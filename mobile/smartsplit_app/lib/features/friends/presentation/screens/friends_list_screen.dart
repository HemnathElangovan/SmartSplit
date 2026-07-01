import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/friends/domain/entities/friend.dart';
import 'package:smartsplit_app/features/friends/presentation/providers/friend_providers.dart';

class FriendsListScreen extends ConsumerWidget {
  const FriendsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final friendsAsync = ref.watch(friendsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Friends'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/friends/search'),
          ),
          IconButton(
            icon: const Icon(Icons.mail_outline),
            onPressed: () => context.push('/friends/requests'),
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
            return EmptyView(
              message: 'No friends yet. Send a friend request to get started.',
              icon: Icons.people_outline,
              action: () => context.push('/friends/send-request'),
              actionLabel: 'Send Request',
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(friendsListProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: page.content.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) =>
                  _FriendTile(friend: page.content[index]),
            ),
          );
        },
      ),
    );
  }
}

class _FriendTile extends StatelessWidget {
  const _FriendTile({required this.friend});

  final Friend friend;

  @override
  Widget build(BuildContext context) {
    final since = friend.friendsSince != null
        ? DateFormat.yMMMd().format(friend.friendsSince!)
        : null;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Text(friend.displayName.isNotEmpty
              ? friend.displayName[0].toUpperCase()
              : '?'),
        ),
        title: Text(friend.displayName),
        subtitle: Text(
          [friend.email, since != null ? 'Friends since $since' : null]
              .whereType<String>()
              .join(' · '),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/friends/${friend.friendUserId}'),
      ),
    );
  }
}
