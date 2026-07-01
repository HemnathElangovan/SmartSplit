import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:smartsplit_app/features/friends/domain/entities/friend_request.dart';
import 'package:smartsplit_app/features/friends/presentation/providers/friend_providers.dart';

class PendingRequestsScreen extends ConsumerWidget {
  const PendingRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(pendingFriendRequestsProvider);
    final actionState = ref.watch(friendControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pending Requests')),
      body: AsyncValueWidget(
        value: requestsAsync,
        onRetry: () => ref.invalidate(pendingFriendRequestsProvider),
        data: (requests) {
          if (requests.isEmpty) {
            return const EmptyView(
              message: 'No pending friend requests.',
              icon: Icons.mail_outline,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) => _RequestCard(
              request: requests[index],
              isLoading: actionState.isLoading,
              onAccept: () => _accept(context, ref, requests[index]),
              onReject: () => _reject(context, ref, requests[index]),
            ),
          );
        },
      ),
    );
  }

  Future<void> _accept(
    BuildContext context,
    WidgetRef ref,
    FriendRequest request,
  ) async {
    final user = await ref.read(authStateProvider.future);
    if (user == null || !context.mounted) return;

    await ref.read(friendControllerProvider.notifier).acceptRequest(
          requestId: request.id,
          senderDisplayName: request.senderDisplayName,
          myDisplayName: user.displayName,
          senderEmail: request.senderEmail,
          myEmail: user.email,
        );

    if (!context.mounted) return;
    final state = ref.read(friendControllerProvider);
    if (state.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error.toString())),
      );
      return;
    }
    ref.invalidate(pendingFriendRequestsProvider);
    ref.invalidate(friendsListProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Friend request accepted')),
    );
  }

  Future<void> _reject(
    BuildContext context,
    WidgetRef ref,
    FriendRequest request,
  ) async {
    await ref.read(friendControllerProvider.notifier).rejectRequest(request.id);
    if (!context.mounted) return;
    final state = ref.read(friendControllerProvider);
    if (state.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error.toString())),
      );
      return;
    }
    ref.invalidate(pendingFriendRequestsProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Friend request rejected')),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.isLoading,
    required this.onAccept,
    required this.onReject,
  });

  final FriendRequest request;
  final bool isLoading;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final date = request.createdAt != null
        ? DateFormat.yMMMd().format(request.createdAt!)
        : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              request.senderDisplayName,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (request.senderEmail != null)
              Text(request.senderEmail!,
                  style: Theme.of(context).textTheme.bodySmall),
            if (request.message != null && request.message!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(request.message!),
            ],
            if (date != null) ...[
              const SizedBox(height: 4),
              Text(date, style: Theme.of(context).textTheme.labelSmall),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: isLoading ? null : onReject,
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: isLoading ? null : onAccept,
                    child: const Text('Accept'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
