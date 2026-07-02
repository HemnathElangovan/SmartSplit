import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/payments/domain/entities/payment.dart';
import 'package:smartsplit_app/features/payments/presentation/providers/payment_providers.dart';

class LedgerScreen extends ConsumerWidget {
  const LedgerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(financialHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Financial Ledger')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(financialHistoryProvider),
        child: AsyncValueWidget(
          value: historyAsync,
          onRetry: () => ref.invalidate(financialHistoryProvider),
          data: (history) {
            final entries = history.ledgerEntries;
            if (entries.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 120),
                  EmptyView(
                    message: 'No ledger events recorded yet.',
                    icon: Icons.account_balance_outlined,
                  ),
                ],
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final entry = entries[index];
                return _LedgerTile(entry: entry);
              },
            );
          },
        ),
      ),
    );
  }
}

class _LedgerTile extends StatelessWidget {
  const _LedgerTile({required this.entry});

  final LedgerEntry entry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colorScheme.primaryContainer,
          child: Icon(_iconForEvent(entry.eventType), size: 20),
        ),
        title: Text(_formatEventType(entry.eventType)),
        subtitle: Text(
          entry.description ?? entry.referenceId ?? 'No reference',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: entry.amount != null
            ? Text(
                '${entry.currency} ${entry.amount!.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleSmall,
              )
            : null,
        onTap: entry.referenceId != null && entry.referenceType == 'PAYMENT'
            ? () => context.push('/payments/${entry.referenceId}')
            : null,
      ),
    );
  }

  IconData _iconForEvent(String eventType) {
    return switch (eventType) {
      'EXPENSE_CREATED' => Icons.receipt_outlined,
      'SETTLEMENT_CREATED' => Icons.handshake_outlined,
      'SETTLEMENT_CONFIRMED' => Icons.check_circle_outline,
      'PAYMENT_INITIATED' => Icons.play_arrow_outlined,
      'PAYMENT_COMPLETED' => Icons.payments_outlined,
      'PAYMENT_CANCELLED' => Icons.cancel_outlined,
      _ => Icons.event_note_outlined,
    };
  }

  String _formatEventType(String eventType) {
    return eventType
        .toLowerCase()
        .split('_')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}
