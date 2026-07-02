import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:smartsplit_app/core/users/user_profile.dart';
import 'package:smartsplit_app/core/users/user_profile_providers.dart';
import 'package:smartsplit_app/core/utils/format_utils.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/expenses/presentation/providers/expense_providers.dart';
import 'package:smartsplit_app/features/expenses/presentation/widgets/expense_participant_tile.dart';
import 'package:smartsplit_app/features/groups/presentation/providers/group_providers.dart';

const _notSpecified = 'Not specified';

String _textOrNotSpecified(String? value) {
  if (value == null || value.trim().isEmpty) return _notSpecified;
  return value.trim();
}

String _dateOrNotSpecified(DateTime? value, DateFormat format) {
  if (value == null) return _notSpecified;
  return format.format(value);
}

class ExpenseDetailScreen extends ConsumerWidget {
  const ExpenseDetailScreen({super.key, required this.expenseId});

  final String expenseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenseAsync = ref.watch(expenseDetailProvider(expenseId));
    final actionState = ref.watch(expenseControllerProvider);
    final dateFormat = DateFormat.yMMMd();
    final dateTimeFormat = DateFormat.yMMMd().add_jm();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/expenses/$expenseId/edit'),
          ),
        ],
      ),
      body: AsyncValueWidget(
        value: expenseAsync,
        onRetry: () => ref.invalidate(expenseDetailProvider(expenseId)),
        data: (expense) {
          final participantIds =
              expense.participants.map((participant) => participant.userId).toList();
          if (expense.paidByUserId.isNotEmpty &&
              !participantIds.contains(expense.paidByUserId)) {
            participantIds.add(expense.paidByUserId);
          }

          final profilesAsync = ref.watch(
            resolvedUserProfilesProvider(
              UserProfileLookupRequest(
                userIds: participantIds,
                groupId: expense.groupId,
              ),
            ),
          );
          final groupAsync = expense.groupId.isNotEmpty
              ? ref.watch(groupDetailProvider(expense.groupId))
              : null;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _textOrNotSpecified(expense.title),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  formatCurrency(
                    expense.grandTotal ?? expense.amount,
                    expense.currency,
                  ),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Column(
                    children: [
                      profilesAsync.when(
                        loading: () => const _ExpenseDetailRow(
                          label: 'Paid By',
                          value: null,
                          isLoading: true,
                        ),
                        error: (_, __) => const _ExpenseDetailRow(
                          label: 'Paid By',
                          value: ResolvedUserProfile.unknownLabel,
                        ),
                        data: (profiles) {
                          final payer = profiles[expense.paidByUserId];
                          return _ExpenseDetailRow(
                            label: 'Paid By',
                            value: payer?.displayName ??
                                ResolvedUserProfile.unknownLabel,
                          );
                        },
                      ),
                      _ExpenseDetailRow(
                        label: 'Shop',
                        value: _textOrNotSpecified(expense.shopName),
                      ),
                      if (groupAsync == null)
                        const _ExpenseDetailRow(
                          label: 'Group',
                          value: _notSpecified,
                        )
                      else
                        _ExpenseDetailRow(
                          label: 'Group',
                          trailing: groupAsync.when(
                            loading: () => const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            ),
                            error: (_, __) => Text(
                              _notSpecified,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                    fontStyle: FontStyle.italic,
                                  ),
                            ),
                            data: (group) => Text(
                              group.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ),
                        ),
                      _ExpenseDetailRow(
                        label: 'Category',
                        value: _textOrNotSpecified(expense.category),
                      ),
                      _ExpenseDetailRow(
                        label: 'Expense Date',
                        value: _dateOrNotSpecified(
                          expense.expenseDate,
                          dateFormat,
                        ),
                      ),
                      _ExpenseDetailRow(
                        label: 'Currency',
                        value: _textOrNotSpecified(expense.currency),
                      ),
                      _ExpenseDetailRow(
                        label: 'Split Type',
                        value: expense.splitType.displayLabel,
                      ),
                      _ExpenseDetailRow(
                        label: 'Notes',
                        value: _textOrNotSpecified(expense.notes),
                        multiline: true,
                      ),
                      _ExpenseDetailRow(
                        label: 'Created Time',
                        value: _dateOrNotSpecified(
                          expense.createdAt,
                          dateTimeFormat,
                        ),
                      ),
                      _ExpenseDetailRow(
                        label: 'Updated Time',
                        value: _dateOrNotSpecified(
                          expense.updatedAt,
                          dateTimeFormat,
                        ),
                      ),
                    ],
                  ),
                ),
                if (expense.participants.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Participants',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  profilesAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (error, _) => ErrorView(
                      error: error,
                      onRetry: () => ref.invalidate(
                        resolvedUserProfilesProvider(
                          UserProfileLookupRequest(
                            userIds: participantIds,
                            groupId: expense.groupId,
                          ),
                        ),
                      ),
                    ),
                    data: (profiles) => Column(
                      children: expense.participants
                          .map(
                            (participant) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: ExpenseParticipantTile(
                                profile: profiles[participant.userId] ??
                                    ResolvedUserProfile.unknown(
                                      participant.userId,
                                    ),
                                shareAmount: participant.shareAmount,
                                currency: expense.currency,
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: actionState.isLoading
                      ? null
                      : () => _duplicate(context, ref),
                  icon: const Icon(Icons.copy),
                  label: const Text('Duplicate'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: actionState.isLoading
                      ? null
                      : () => _confirmDelete(context, ref),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _duplicate(BuildContext context, WidgetRef ref) async {
    final duplicate = await ref
        .read(expenseControllerProvider.notifier)
        .duplicateExpense(expenseId);
    if (!context.mounted) return;
    if (duplicate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ref.read(expenseControllerProvider).error.toString()),
        ),
      );
      return;
    }
    ref.invalidate(expensesListProvider);
    context.push('/expenses/${duplicate.id}');
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Expense'),
        content: const Text('Are you sure you want to delete this expense?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await ref.read(expenseControllerProvider.notifier).deleteExpense(expenseId);
    if (!context.mounted) return;

    final state = ref.read(expenseControllerProvider);
    if (state.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error.toString())),
      );
      return;
    }

    ref.invalidate(expensesListProvider);
    context.go('/expenses');
  }
}

class _ExpenseDetailRow extends StatelessWidget {
  const _ExpenseDetailRow({
    required this.label,
    this.value,
    this.trailing,
    this.multiline = false,
    this.isLoading = false,
  }) : assert(value != null || trailing != null || isLoading);

  final String label;
  final String? value;
  final Widget? trailing;
  final bool multiline;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontStyle: value == _notSpecified ? FontStyle.italic : null,
    );
    final valueStyle = theme.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w500,
      fontStyle: value == _notSpecified ? FontStyle.italic : null,
      color: value == _notSpecified
          ? theme.colorScheme.onSurfaceVariant
          : null,
    );

    if (multiline) {
      final displayValue = value ?? _notSpecified;
      final isMissing = displayValue == _notSpecified;
      return ListTile(
        title: Text(label),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            displayValue,
            style: isMissing
                ? mutedStyle
                : theme.textTheme.bodyMedium,
          ),
        ),
      );
    }

    return ListTile(
      title: Text(label),
      trailing: isLoading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : trailing ??
              Text(
                value ?? _notSpecified,
                style: valueStyle,
              ),
    );
  }
}
