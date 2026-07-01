import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/groups/domain/entities/group.dart';
import 'package:smartsplit_app/features/groups/presentation/providers/group_providers.dart';

class GroupInvitationsScreen extends ConsumerWidget {
  const GroupInvitationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invitationsAsync = ref.watch(pendingGroupInvitationsProvider);
    final actionState = ref.watch(groupControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Group Invitations')),
      body: AsyncValueWidget(
        value: invitationsAsync,
        onRetry: () => ref.invalidate(pendingGroupInvitationsProvider),
        data: (invitations) {
          if (invitations.isEmpty) {
            return const EmptyView(
              message: 'No pending group invitations.',
              icon: Icons.mail_outline,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: invitations.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) => _InvitationCard(
              invitation: invitations[index],
              isLoading: actionState.isLoading,
              onAccept: () => _accept(context, ref, invitations[index]),
              onReject: () => _reject(context, ref, invitations[index]),
            ),
          );
        },
      ),
    );
  }

  Future<void> _accept(
    BuildContext context,
    WidgetRef ref,
    GroupInvitation invitation,
  ) async {
    await ref
        .read(groupControllerProvider.notifier)
        .acceptInvitation(invitation.id);

    if (!context.mounted) return;
    final state = ref.read(groupControllerProvider);
    if (state.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error.toString())),
      );
      return;
    }

    ref.invalidate(pendingGroupInvitationsProvider);
    ref.invalidate(groupsListProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Invitation accepted')),
    );
    context.push('/groups/${invitation.groupId}');
  }

  Future<void> _reject(
    BuildContext context,
    WidgetRef ref,
    GroupInvitation invitation,
  ) async {
    await ref
        .read(groupControllerProvider.notifier)
        .rejectInvitation(invitation.id);

    if (!context.mounted) return;
    final state = ref.read(groupControllerProvider);
    if (state.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error.toString())),
      );
      return;
    }

    ref.invalidate(pendingGroupInvitationsProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Invitation rejected')),
    );
  }
}

class _InvitationCard extends StatelessWidget {
  const _InvitationCard({
    required this.invitation,
    required this.isLoading,
    required this.onAccept,
    required this.onReject,
  });

  final GroupInvitation invitation;
  final bool isLoading;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final date = invitation.createdAt != null
        ? DateFormat.yMMMd().format(invitation.createdAt!)
        : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              invitation.groupName,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (date != null)
              Text(date, style: Theme.of(context).textTheme.labelSmall),
            if (invitation.message != null && invitation.message!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(invitation.message!),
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
