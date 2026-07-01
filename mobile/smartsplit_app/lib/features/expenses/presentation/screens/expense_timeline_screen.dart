import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';
import 'package:smartsplit_app/features/expenses/presentation/providers/expense_providers.dart';
import 'package:smartsplit_app/features/expenses/presentation/widgets/bill_summary_card.dart';

class ExpenseTimelineScreen extends ConsumerStatefulWidget {
  const ExpenseTimelineScreen({super.key, this.recentOnly = false});

  final bool recentOnly;

  @override
  ConsumerState<ExpenseTimelineScreen> createState() =>
      _ExpenseTimelineScreenState();
}

class _ExpenseTimelineScreenState extends ConsumerState<ExpenseTimelineScreen> {
  final _searchController = TextEditingController();
  DateTime? _from;
  DateTime? _to;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    ref.read(expenseFiltersProvider.notifier).state = ExpenseFilters(
      from: _from,
      to: _to,
      search: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
    );
    if (!widget.recentOnly) {
      ref.invalidate(expenseTimelineProvider);
    }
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
    final timelineAsync = widget.recentOnly
        ? ref.watch(expenseRecentProvider)
        : ref.watch(expenseTimelineProvider);
    final dateFormat = DateFormat.yMMMd();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.recentOnly ? 'Recent Expenses' : 'Expense Timeline'),
      ),
      body: Column(
        children: [
          if (!widget.recentOnly)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          labelText: 'Search',
                          prefixIcon: Icon(Icons.search),
                        ),
                        onSubmitted: (_) => _applyFilters(),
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
                                _to != null
                                    ? dateFormat.format(_to!)
                                    : 'To',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _applyFilters,
                        child: const Text('Apply Filters'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            child: AsyncValueWidget(
              value: timelineAsync,
              onRetry: () => ref.invalidate(
                widget.recentOnly
                    ? expenseRecentProvider
                    : expenseTimelineProvider,
              ),
              data: (page) {
                if (page.content.isEmpty) {
                  return const EmptyView(
                    message: 'No expenses found.',
                    icon: Icons.timeline,
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(
                    widget.recentOnly
                        ? expenseRecentProvider
                        : expenseTimelineProvider,
                  ),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: page.content.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final entry = page.content[index];
                      return _TimelineTile(entry: entry);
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

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({required this.entry});

  final ExpenseTimelineEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = currencyFormat(entry.currency);
    final dateFormat = DateFormat.yMMMd();

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/expenses/${entry.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  entry.shopName != null
                      ? Icons.restaurant
                      : Icons.receipt_long,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        if (entry.shopName != null) entry.shopName,
                        if (entry.expenseDate != null)
                          dateFormat.format(entry.expenseDate!),
                        '${entry.participantCount} people',
                      ].whereType<String>().join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    currency.format(entry.grandTotal),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (entry.hasReceipt)
                    Icon(
                      Icons.receipt,
                      size: 14,
                      color: theme.colorScheme.outline,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
