import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';
import 'package:smartsplit_app/features/expenses/presentation/providers/expense_providers.dart';

class ExpensesListScreen extends ConsumerStatefulWidget {
  const ExpensesListScreen({super.key});

  @override
  ConsumerState<ExpensesListScreen> createState() => _ExpensesListScreenState();
}

class _ExpensesListScreenState extends ConsumerState<ExpensesListScreen> {
  final _searchController = TextEditingController();
  final _categoryController = TextEditingController();
  final _groupIdController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    _categoryController.dispose();
    _groupIdController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    ref.read(expenseFiltersProvider.notifier).state = ExpenseFilters(
      search: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
      category: _categoryController.text.trim().isEmpty
          ? null
          : _categoryController.text.trim(),
      groupId: _groupIdController.text.trim().isEmpty
          ? null
          : _groupIdController.text.trim(),
    );
  }

  void _clearFilters() {
    _searchController.clear();
    _categoryController.clear();
    _groupIdController.clear();
    ref.read(expenseFiltersProvider.notifier).state = const ExpenseFilters();
  }

  @override
  Widget build(BuildContext context) {
    final expensesAsync = ref.watch(expensesListProvider);
    final currency = NumberFormat.currency(symbol: '\$');

    return Scaffold(
      appBar: AppBar(title: const Text('All Expenses')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/expenses/create'),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Search expenses...',
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                  onSubmitted: (_) => _applyFilters(),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _categoryController,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _groupIdController,
                        decoration: const InputDecoration(
                          labelText: 'Group ID',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _clearFilters,
                        child: const Text('Clear'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: _applyFilters,
                        child: const Text('Apply'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: AsyncValueWidget(
              value: expensesAsync,
              onRetry: () => ref.invalidate(expensesListProvider),
              data: (page) {
                if (page.content.isEmpty) {
                  return const EmptyView(
                    message: 'No expenses match your filters.',
                    icon: Icons.receipt_long_outlined,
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
                          title: Text(expense.title),
                          subtitle: Text(
                            [
                              expense.category,
                              expense.expenseDate != null
                                  ? DateFormat.yMMMd()
                                      .format(expense.expenseDate!)
                                  : null,
                            ].whereType<String>().join(' · '),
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
