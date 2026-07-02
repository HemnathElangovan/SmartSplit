import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/payments/presentation/providers/payment_providers.dart';

class SettlementReceiptScreen extends ConsumerWidget {
  const SettlementReceiptScreen({super.key, required this.paymentId});

  final String paymentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(paymentDetailProvider(paymentId));

    return Scaffold(
      appBar: AppBar(title: const Text('Settlement Receipt')),
      body: AsyncValueWidget(
        value: detailAsync,
        onRetry: () => ref.invalidate(paymentDetailProvider(paymentId)),
        data: (detail) {
          final receipt = detail.receipt;
          if (receipt == null) {
            return const EmptyView(
              message: 'Receipt not available for this payment.',
              icon: Icons.receipt_long_outlined,
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      size: 48,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Payment Receipt',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      receipt.receiptNumber,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const Divider(height: 32),
                    _ReceiptRow(
                        label: 'Amount',
                        value:
                            '${receipt.currency} ${receipt.amount.toStringAsFixed(2)}'),
                    _ReceiptRow(label: 'Payer', value: receipt.payerId),
                    _ReceiptRow(label: 'Receiver', value: receipt.receiverId),
                    _ReceiptRow(
                        label: 'Method', value: receipt.paymentMethod),
                    if (receipt.settlementId != null)
                      _ReceiptRow(
                          label: 'Settlement', value: receipt.settlementId!),
                    if (receipt.issuedAt != null)
                      _ReceiptRow(
                        label: 'Issued',
                        value: receipt.issuedAt!.toLocal().toString(),
                      ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'This receipt confirms that the settlement payment was completed successfully.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  )),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
