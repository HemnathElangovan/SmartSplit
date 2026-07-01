import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/groups/domain/entities/group.dart';
import 'package:smartsplit_app/features/groups/presentation/providers/group_providers.dart';

class GroupsDashboardScreen extends ConsumerWidget {
  const GroupsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(groupsListProvider);
    final invitationsAsync = ref.watch(pendingGroupInvitationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Groups'),
        actions: [
          IconButton(
            icon: const Icon(Icons.mail_outline),
            onPressed: () => context.push('/groups/invitations'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/groups/create'),
        icon: const Icon(Icons.group_add),
        label: const Text('Create Group'),
      ),
      body: Column(
        children: [
          invitationsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (invitations) {
              if (invitations.isEmpty) return const SizedBox.shrink();
              return MaterialBanner(
                content: Text(
                  '${invitations.length} pending group invitation${invitations.length == 1 ? '' : 's'}',
                ),
                leading: const Icon(Icons.mail),
                actions: [
                  TextButton(
                    onPressed: () => context.push('/groups/invitations'),
                    child: const Text('View'),
                  ),
                ],
              );
            },
          ),
          Expanded(
            child: AsyncValueWidget(
              value: groupsAsync,
              onRetry: () => ref.invalidate(groupsListProvider),
              data: (page) {
                if (page.content.isEmpty) {
                  return EmptyView(
                    message: 'No groups yet. Create one to start splitting expenses.',
                    icon: Icons.groups_outlined,
                    action: () => context.push('/groups/create'),
                    actionLabel: 'Create Group',
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(groupsListProvider),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: page.content.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) =>
                        _GroupTile(group: page.content[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupTile extends StatelessWidget {
  const _GroupTile({required this.group});

  final ExpenseGroup group;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Text(group.name.isNotEmpty ? group.name[0].toUpperCase() : 'G'),
        ),
        title: Text(group.name),
        subtitle: Text(
          '${group.memberCount} member${group.memberCount == 1 ? '' : 's'} · ${group.defaultCurrency}',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/groups/${group.id}'),
      ),
    );
  }
}
