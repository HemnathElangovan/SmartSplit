import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';
import 'package:smartsplit_app/features/expenses/presentation/providers/expense_providers.dart';
import 'package:smartsplit_app/features/expenses/presentation/widgets/bill_summary_card.dart';

class ExpensesDashboardScreen extends ConsumerWidget {
  const ExpensesDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentAsync = ref.watch(expenseRecentProvider);
    final expensesAsync = ref.watch(expensesListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.timeline),
            tooltip: 'Timeline',
            onPressed: () => context.push('/expenses/timeline'),
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => context.push('/expenses/history'),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => context.push('/expenses/list'),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'builder',
            onPressed: () => context.push('/expenses/builder'),
            icon: const Icon(Icons.restaurant_menu),
            label: const Text('Expense Builder'),
          ),
          const SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'quick',
            onPressed: () => context.push('/expenses/builder'),
            child: const Icon(Icons.add),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(expenseRecentProvider);
          ref.invalidate(expensesListProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            expensesAsync.when(
              loading: () => const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
              error: (e, _) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Overview unavailable: $e'),
                ),
              ),
              data: (page) {
                final total = page.content.fold<double>(
                  0,
                  (sum, e) => sum + (e.grandTotal ?? e.amount),
                );
                final currency = page.content.isNotEmpty
                    ? currencyFormat(page.content.first.currency)
                    : NumberFormat.currency(symbol: '\$');

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Overview',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _StatTile(
                                label: 'Total',
                                value: currency.format(total),
                                icon: Icons.payments_outlined,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatTile(
                                label: 'Count',
                                value: '${page.totalElements}',
                                icon: Icons.receipt_long_outlined,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'Recent',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => context.push('/expenses/recent'),
                  child: const Text('See all'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            AsyncValueWidget(
              value: recentAsync,
              onRetry: () => ref.invalidate(expenseRecentProvider),
              data: (page) {
                if (page.content.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: EmptyView(
                      message:
                          'No expenses yet. Try the Expense Builder to add one.',
                      icon: Icons.receipt_long_outlined,
                    ),
                  );
                }
                return Column(
                  children: page.content.take(5).map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _TimelineTile(entry: entry),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .primaryContainer
            .withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20),
          const SizedBox(height: 8),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({required this.entry});

  final ExpenseTimelineEntry entry;

  @override
  Widget build(BuildContext context) {
    final currency = currencyFormat(entry.currency);
    final dateFormat = DateFormat.yMMMd();

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(
            entry.shopName != null ? Icons.restaurant : Icons.receipt,
            size: 20,
          ),
        ),
        title: Text(entry.title),
        subtitle: Text(
          [
            entry.shopName,
            if (entry.expenseDate != null)
              dateFormat.format(entry.expenseDate!),
          ].whereType<String>().join(' · '),
        ),
        trailing: Text(
          currency.format(entry.grandTotal),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        onTap: () => context.push('/expenses/${entry.id}'),
      ),
    );
  }
}
