import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';
import 'package:smartsplit_app/features/expenses/presentation/providers/expense_providers.dart';

class ExpenseHistoryScreen extends ConsumerStatefulWidget {
  const ExpenseHistoryScreen({super.key});

  @override
  ConsumerState<ExpenseHistoryScreen> createState() =>
      _ExpenseHistoryScreenState();
}

class _ExpenseHistoryScreenState extends ConsumerState<ExpenseHistoryScreen> {
  DateTime? _from;
  DateTime? _to;

  void _applyDateFilter() {
    ref.read(expenseFiltersProvider.notifier).state = ExpenseFilters(
      from: _from,
      to: _to,
    );
  }

  Future<void> _pickFrom() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _from ?? DateTime.now().subtract(const Duration(days: 30)),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _from = picked);
  }

  Future<void> _pickTo() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _to ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _to = picked);
  }

  @override
  Widget build(BuildContext context) {
    final expensesAsync = ref.watch(expensesListProvider);
    final currency = NumberFormat.currency(symbol: '\$');
    final dateFormat = DateFormat.yMMMd();

    return Scaffold(
      appBar: AppBar(title: const Text('Expense History')),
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
                      'Date Range',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickFrom,
                            icon: const Icon(Icons.date_range, size: 18),
                            label: Text(
                              _from != null
                                  ? dateFormat.format(_from!)
                                  : 'From',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickTo,
                            icon: const Icon(Icons.date_range, size: 18),
                            label: Text(
                              _to != null ? dateFormat.format(_to!) : 'To',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _applyDateFilter,
                      child: const Text('Apply Filter'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: AsyncValueWidget(
              value: expensesAsync,
              onRetry: () => ref.invalidate(expensesListProvider),
              data: (page) {
                if (page.content.isEmpty) {
                  return const EmptyView(
                    message: 'No expenses in this date range.',
                    icon: Icons.history,
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(expensesListProvider),
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: page.content.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final expense = page.content[index];
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.history),
                          title: Text(expense.title),
                          subtitle: Text(
                            expense.expenseDate != null
                                ? dateFormat.format(expense.expenseDate!)
                                : 'No date',
                          ),
                          trailing: Text(currency.format(expense.amount)),
                          onTap: () =>
                              context.push('/expenses/${expense.id}'),
                        ),
                      );
                    },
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
