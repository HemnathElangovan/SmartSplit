import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/groups/domain/entities/group.dart';
import 'package:smartsplit_app/features/groups/presentation/providers/group_providers.dart';

class GroupMembersScreen extends ConsumerStatefulWidget {
  const GroupMembersScreen({super.key, required this.groupId});

  final String groupId;

  @override
  ConsumerState<GroupMembersScreen> createState() => _GroupMembersScreenState();
}

class _GroupMembersScreenState extends ConsumerState<GroupMembersScreen> {
  final _userIdController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _userIdController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _invite() async {
    if (_userIdController.text.trim().isEmpty ||
        _nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User ID and display name are required')),
      );
      return;
    }

    await ref.read(groupControllerProvider.notifier).inviteMember(
          widget.groupId,
          userId: _userIdController.text.trim(),
          displayName: _nameController.text.trim(),
          email: _emailController.text.trim().isEmpty
              ? null
              : _emailController.text.trim(),
        );

    if (!mounted) return;
    final state = ref.read(groupControllerProvider);
    if (state.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error.toString())),
      );
      return;
    }

    _userIdController.clear();
    _nameController.clear();
    _emailController.clear();
    ref.invalidate(groupMembersProvider(widget.groupId));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Invitation sent')),
    );
  }

  Future<void> _removeMember(GroupMember member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Member'),
        content: Text('Remove ${member.displayName} from the group?'),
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

    if (confirmed != true || !mounted) return;

    await ref.read(groupControllerProvider.notifier).removeMember(
          widget.groupId,
          member.userId,
        );

    if (!mounted) return;
    final state = ref.read(groupControllerProvider);
    if (state.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error.toString())),
      );
      return;
    }

    ref.invalidate(groupMembersProvider(widget.groupId));
    ref.invalidate(groupDetailProvider(widget.groupId));
  }

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(groupMembersProvider(widget.groupId));
    final actionState = ref.watch(groupControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Members')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Invite Member',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _userIdController,
                      decoration: const InputDecoration(
                        labelText: 'User ID',
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Display Name',
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email (optional)',
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: actionState.isLoading ? null : _invite,
                      child: const Text('Send Invitation'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: AsyncValueWidget(
              value: membersAsync,
              onRetry: () =>
                  ref.invalidate(groupMembersProvider(widget.groupId)),
              data: (members) {
                if (members.isEmpty) {
                  return const EmptyView(
                    message: 'No members found.',
                    icon: Icons.people_outline,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: members.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final member = members[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(member.displayName[0].toUpperCase()),
                        ),
                        title: Text(member.displayName),
                        subtitle: Text('${member.role}${member.email != null ? ' · ${member.email}' : ''}'),
                        trailing: member.role != 'OWNER'
                            ? IconButton(
                                icon: const Icon(Icons.person_remove_outlined),
                                onPressed: actionState.isLoading
                                    ? null
                                    : () => _removeMember(member),
                              )
                            : null,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
