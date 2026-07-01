import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/balances/presentation/providers/balance_providers.dart';
import 'package:smartsplit_app/features/balances/presentation/widgets/balance_card.dart';

class FriendBalanceScreen extends ConsumerWidget {
  const FriendBalanceScreen({super.key, required this.friendUserId});

  final String friendUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(friendBalanceProvider(friendUserId));

    return Scaffold(
      appBar: AppBar(title: const Text('Friend Balance')),
      body: AsyncValueWidget(
        value: balanceAsync,
        onRetry: () => ref.invalidate(friendBalanceProvider(friendUserId)),
        data: (balance) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            FriendBalanceTile(balance: balance),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Details',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    _DetailRow(
                      label: 'Friend ID',
                      value: balance.friendUserId,
                    ),
                    _DetailRow(label: 'Direction', value: balance.direction),
                    _DetailRow(label: 'Currency', value: balance.currency),
                  ],
                ),
              ),
            ),
          ],
        ),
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
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
