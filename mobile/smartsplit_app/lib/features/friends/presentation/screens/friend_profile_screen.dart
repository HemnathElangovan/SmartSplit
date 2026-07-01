import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/friends/presentation/providers/friend_providers.dart';

class FriendProfileScreen extends ConsumerWidget {
  const FriendProfileScreen({super.key, required this.friendUserId});

  final String friendUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final friendAsync = ref.watch(friendByUserIdProvider(friendUserId));
    final actionState = ref.watch(friendControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Friend Profile')),
      body: AsyncValueWidget(
        value: friendAsync,
        onRetry: () => ref.invalidate(friendByUserIdProvider(friendUserId)),
        data: (friend) {
          if (friend == null) {
            return const EmptyView(
              message: 'Friend not found in your friends list.',
              icon: Icons.person_off_outlined,
            );
          }

          final since = friend.friendsSince != null
              ? DateFormat.yMMMd().format(friend.friendsSince!)
              : 'Unknown';

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 48,
                  child: Text(
                    friend.displayName[0].toUpperCase(),
                    style: const TextStyle(fontSize: 36),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  friend.displayName,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                if (friend.email != null) ...[
                  const SizedBox(height: 8),
                  Text(friend.email!),
                ],
                const SizedBox(height: 24),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: const Text('Friends since'),
                    subtitle: Text(since),
                  ),
                ),
                const Spacer(),
                OutlinedButton.icon(
                  onPressed: actionState.isLoading
                      ? null
                      : () => _confirmRemove(context, ref),
                  icon: const Icon(Icons.person_remove_outlined),
                  label: const Text('Remove Friend'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmRemove(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Friend'),
        content: const Text(
          'Are you sure you want to remove this friend? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await ref.read(friendControllerProvider.notifier).removeFriend(friendUserId);
    if (!context.mounted) return;

    final state = ref.read(friendControllerProvider);
    if (state.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error.toString())),
      );
      return;
    }

    ref.invalidate(friendsListProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Friend removed')),
    );
    context.go('/friends');
  }
}
