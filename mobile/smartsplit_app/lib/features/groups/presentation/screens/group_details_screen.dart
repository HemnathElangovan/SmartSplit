import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/groups/presentation/providers/group_providers.dart';

class GroupDetailsScreen extends ConsumerWidget {
  const GroupDetailsScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupAsync = ref.watch(groupDetailProvider(groupId));
    final actionState = ref.watch(groupControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.people_outline),
            onPressed: () => context.push('/groups/$groupId/members'),
          ),
        ],
      ),
      body: AsyncValueWidget(
        value: groupAsync,
        onRetry: () => ref.invalidate(groupDetailProvider(groupId)),
        data: (group) => SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                group.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              if (group.description != null) ...[
                const SizedBox(height: 8),
                Text(group.description!),
              ],
              const SizedBox(height: 24),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.code),
                      title: const Text('Invite Code'),
                      subtitle: Text(group.inviteCode),
                      trailing: IconButton(
                        icon: const Icon(Icons.copy),
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: group.inviteCode),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Invite code copied')),
                          );
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.attach_money),
                      title: const Text('Currency'),
                      subtitle: Text(group.defaultCurrency),
                    ),
                    ListTile(
                      leading: const Icon(Icons.people),
                      title: const Text('Members'),
                      subtitle: Text('${group.memberCount} members'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/groups/$groupId/members'),
                    ),
                    if (group.myRole != null)
                      ListTile(
                        leading: const Icon(Icons.badge_outlined),
                        title: const Text('Your Role'),
                        subtitle: Text(group.myRole!),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: actionState.isLoading
                    ? null
                    : () => context.push('/groups/$groupId/members'),
                icon: const Icon(Icons.person_add),
                label: const Text('Manage Members'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: actionState.isLoading
                    ? null
                    : () => _confirmLeave(context, ref),
                icon: const Icon(Icons.exit_to_app),
                label: const Text('Leave Group'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLeave(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave Group'),
        content: const Text('Are you sure you want to leave this group?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await ref.read(groupControllerProvider.notifier).leaveGroup(groupId);
    if (!context.mounted) return;

    final state = ref.read(groupControllerProvider);
    if (state.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error.toString())),
      );
      return;
    }

    ref.invalidate(groupsListProvider);
    context.go('/groups');
  }
}
