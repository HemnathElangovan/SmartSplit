import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';
import 'package:smartsplit_app/features/expenses/presentation/providers/expense_providers.dart';
import 'package:smartsplit_app/features/groups/domain/entities/group.dart';
import 'package:smartsplit_app/features/groups/presentation/providers/group_providers.dart';

class ExpensesListScreen extends ConsumerStatefulWidget {
  const ExpensesListScreen({super.key});

  @override
  ConsumerState<ExpensesListScreen> createState() => _ExpensesListScreenState();
}

class _ExpensesListScreenState extends ConsumerState<ExpensesListScreen> {
  final _searchController = TextEditingController();
  final _categoryController = TextEditingController();
  ExpenseGroup? _selectedGroup;

  @override
  void dispose() {
    _searchController.dispose();
    _categoryController.dispose();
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
      groupId: _selectedGroup?.id,
    );
  }

  void _clearFilters() {
    _searchController.clear();
    _categoryController.clear();
    setState(() => _selectedGroup = null);
    ref.read(expenseFiltersProvider.notifier).state = const ExpenseFilters();
  }

  @override
  Widget build(BuildContext context) {
    final expensesAsync = ref.watch(expensesListProvider);
    final groupsAsync = ref.watch(groupsListProvider);
    final currency = NumberFormat.currency(symbol: '\$');

    return Scaffold(
      appBar: AppBar(title: const Text('All Expenses')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/expenses/builder'),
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
                      child: groupsAsync.when(
                        loading: () => const LinearProgressIndicator(),
                        error: (_, __) => const SizedBox.shrink(),
                        data: (page) => DropdownButtonFormField<ExpenseGroup?>(
                          value: _selectedGroup,
                          decoration: const InputDecoration(
                            labelText: 'Group',
                            isDense: true,
                          ),
                          items: [
                            const DropdownMenuItem<ExpenseGroup?>(
                              value: null,
                              child: Text('All groups'),
                            ),
                            ...page.content.map(
                              (group) => DropdownMenuItem<ExpenseGroup?>(
                                value: group,
                                child: Text(group.name),
                              ),
                            ),
                          ],
                          onChanged: (group) =>
                              setState(() => _selectedGroup = group),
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
