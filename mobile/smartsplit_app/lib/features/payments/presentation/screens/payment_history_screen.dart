import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/theme/app_spacing.dart';
import 'package:smartsplit_app/core/widgets/app_ui_components.dart';
import 'package:smartsplit_app/core/widgets/empty_state.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/payments/domain/entities/payment.dart';
import 'package:smartsplit_app/features/payments/presentation/providers/payment_providers.dart';
import 'package:smartsplit_app/features/payments/presentation/widgets/payment_tile.dart';

class PaymentHistoryScreen extends ConsumerStatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  ConsumerState<PaymentHistoryScreen> createState() =>
      _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends ConsumerState<PaymentHistoryScreen> {
  int _filterIndex = 0;

  static const _filters = ['All', 'Today', 'Week', 'Month'];

  List<Payment> _filterPayments(List<Payment> payments) {
    final now = DateTime.now();
    switch (_filterIndex) {
      case 1:
        return payments.where((p) {
          final d = p.createdAt;
          return d != null &&
              d.year == now.year &&
              d.month == now.month &&
              d.day == now.day;
        }).toList();
      case 2:
        final weekAgo = now.subtract(const Duration(days: 7));
        return payments
            .where((p) => p.createdAt != null && p.createdAt!.isAfter(weekAgo))
            .toList();
      case 3:
        return payments
            .where((p) =>
                p.createdAt != null &&
                p.createdAt!.year == now.year &&
                p.createdAt!.month == now.month)
            .toList();
      default:
        return payments;
    }
  }

  @override
  Widget build(BuildContext context) {
    final paymentsAsync = ref.watch(paymentsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payments'),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined),
            tooltip: 'Ledger',
            onPressed: () => context.push('/payments/ledger'),
          ),
        ],
      ),
      body: Column(
        children: [
          FilterChipsRow(
            labels: _filters,
            selectedIndex: _filterIndex,
            onSelected: (i) => setState(() => _filterIndex = i),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.invalidate(paymentsListProvider),
              child: AsyncValueWidget(
                value: paymentsAsync,
                onRetry: () => ref.invalidate(paymentsListProvider),
                data: (payments) {
                  final filtered = _filterPayments(payments);
                  if (filtered.isEmpty) {
                    return ListView(
                      children: const [
                        SizedBox(height: 80),
                        EmptyState(
                          headline: 'No Payments',
                          description: 'Everything is settled.',
                          icon: Icons.payments_outlined,
                        ),
                      ],
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final payment = filtered[index];
                      return PaymentTile(
                        payment: payment,
                        onTap: () => context.push('/payments/${payment.id}'),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
