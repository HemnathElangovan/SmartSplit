import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/expenses/presentation/providers/expense_providers.dart';

class ExpenseDetailScreen extends ConsumerWidget {
  const ExpenseDetailScreen({super.key, required this.expenseId});

  final String expenseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenseAsync = ref.watch(expenseDetailProvider(expenseId));
    final actionState = ref.watch(expenseControllerProvider);
    final currency = NumberFormat.currency(symbol: '\$');
    final dateFormat = DateFormat.yMMMd();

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
        data: (expense) => SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                expense.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                currency.format(expense.amount),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 24),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Category'),
                      trailing: Text(expense.category ?? '—'),
                    ),
                    ListTile(
                      title: const Text('Date'),
                      trailing: Text(
                        expense.expenseDate != null
                            ? dateFormat.format(expense.expenseDate!)
                            : '—',
                      ),
                    ),
                    ListTile(
                      title: const Text('Split Type'),
                      trailing: Text(expense.splitType.toApiValue()),
                    ),
                    ListTile(
                      title: const Text('Currency'),
                      trailing: Text(expense.currency),
                    ),
                    if (expense.notes != null)
                      ListTile(
                        title: const Text('Notes'),
                        subtitle: Text(expense.notes!),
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
                ...expense.participants.map(
                  (p) => Card(
                    child: ListTile(
                      title: Text(p.userId),
                      trailing: p.shareAmount != null
                          ? Text(currency.format(p.shareAmount))
                          : null,
                    ),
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
        ),
      ),
    );
  }

  Future<void> _duplicate(BuildContext context, WidgetRef ref) async {
    final duplicate =
        await ref.read(expenseControllerProvider.notifier).duplicateExpense(expenseId);
    if (!context.mounted) return;
    if (duplicate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ref.read(expenseControllerProvider).error.toString())),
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
