import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/theme/app_colors.dart';
import 'package:smartsplit_app/core/theme/app_spacing.dart';
import 'package:smartsplit_app/core/widgets/empty_state.dart';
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
          invitationsAsync.when(
            data: (invitations) => invitations.isNotEmpty
                ? Badge(
                    label: Text('${invitations.length}'),
                    child: IconButton(
                      icon: const Icon(Icons.mail_outline),
                      onPressed: () => context.push('/groups/invitations'),
                    ),
                  )
                : IconButton(
                    icon: const Icon(Icons.mail_outline),
                    onPressed: () => context.push('/groups/invitations'),
                  ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/groups/create'),
        icon: const Icon(Icons.group_add),
        label: const Text('Create Group'),
      ),
      body: AsyncValueWidget(
        value: groupsAsync,
        onRetry: () => ref.invalidate(groupsListProvider),
        data: (page) {
          if (page.content.isEmpty) {
            return EmptyState(
              headline: 'No Groups Yet',
              description: 'Create a group to split expenses with friends.',
              icon: Icons.groups_outlined,
              actionLabel: 'Create Group',
              onAction: () => context.push('/groups/create'),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(groupsListProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: page.content.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) =>
                  _GroupCard(group: page.content[index]),
            ),
          );
        },
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.group});

  final ExpenseGroup group;

  @override
  Widget build(BuildContext context) {
    final colors = [
      AppColors.primary,
      AppColors.secondary,
      AppColors.success,
      AppColors.info,
    ];
    final color = colors[group.name.hashCode.abs() % colors.length];

    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/groups/${group.id}'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(Icons.groups, color: color, size: 28),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${group.memberCount} members · ${group.defaultCurrency}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (group.description != null &&
                        group.description!.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        group.description!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.handshake_outlined),
                tooltip: 'Settle up',
                onPressed: () => context.push('/groups/${group.id}/settlement'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
