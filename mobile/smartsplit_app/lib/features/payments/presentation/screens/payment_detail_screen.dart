import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/payments/presentation/providers/payment_providers.dart';
import 'package:smartsplit_app/features/payments/presentation/widgets/payment_status_chip.dart';

class PaymentDetailScreen extends ConsumerWidget {
  const PaymentDetailScreen({super.key, required this.paymentId});

  final String paymentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(paymentDetailProvider(paymentId));
    final controller = ref.watch(paymentControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Payment Details')),
      body: AsyncValueWidget(
        value: detailAsync,
        onRetry: () => ref.invalidate(paymentDetailProvider(paymentId)),
        data: (detail) {
          final payment = detail.payment;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${payment.currency} ${payment.amount.toStringAsFixed(2)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                          PaymentStatusChip(status: payment.status),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _DetailRow(label: 'Payer', value: payment.payerId),
                      _DetailRow(label: 'Receiver', value: payment.receiverId),
                      _DetailRow(
                          label: 'Method', value: payment.paymentMethod),
                      if (payment.settlementId != null)
                        _DetailRow(
                            label: 'Settlement', value: payment.settlementId!),
                      if (payment.description != null)
                        _DetailRow(
                            label: 'Description', value: payment.description!),
                      _DetailRow(
                        label: 'Paid',
                        value:
                            '${payment.currency} ${payment.paidAmount.toStringAsFixed(2)}',
                      ),
                      _DetailRow(
                        label: 'Remaining',
                        value:
                            '${payment.currency} ${payment.remainingAmount.toStringAsFixed(2)}',
                      ),
                    ],
                  ),
                ),
              ),
              if (detail.auditLogs.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text('Audit Trail',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ...detail.auditLogs.map(
                  (log) => Card(
                    child: ListTile(
                      title: Text(
                          'Balance: ${log.beforeBalance.toStringAsFixed(2)} → ${log.afterBalance.toStringAsFixed(2)}'),
                      subtitle: Text(log.referenceType),
                    ),
                  ),
                ),
              ],
              if (detail.history.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text('Status History',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ...detail.history.map(
                  (h) => Card(
                    child: ListTile(
                      title: Text('${h.fromStatus ?? '—'} → ${h.toStatus}'),
                      subtitle: Text(h.note ?? h.changedBy),
                    ),
                  ),
                ),
              ],
              if (detail.receipt != null) ...[
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () =>
                      context.push('/payments/${payment.id}/receipt'),
                  icon: const Icon(Icons.receipt_long),
                  label: const Text('View Receipt'),
                ),
              ],
              if (payment.isPending) ...[
                const SizedBox(height: 24),
                if (controller.isLoading)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  FilledButton(
                    onPressed: () async {
                      await ref
                          .read(paymentControllerProvider.notifier)
                          .completePayment(payment.id, afterBalance: 0);
                      ref.invalidate(paymentDetailProvider(paymentId));
                      ref.invalidate(paymentsListProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Payment completed')),
                        );
                      }
                    },
                    child: const Text('Mark as Paid'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () async {
                      await ref
                          .read(paymentControllerProvider.notifier)
                          .cancelPayment(payment.id);
                      ref.invalidate(paymentDetailProvider(paymentId));
                      ref.invalidate(paymentsListProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Payment cancelled')),
                        );
                      }
                    },
                    child: const Text('Cancel Payment'),
                  ),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
