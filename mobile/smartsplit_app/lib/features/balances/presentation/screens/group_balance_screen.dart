import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/theme/app_spacing.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/balances/presentation/providers/balance_providers.dart';
import 'package:smartsplit_app/features/balances/presentation/widgets/balance_card.dart';
import 'package:smartsplit_app/features/groups/presentation/providers/group_providers.dart';

class GroupBalanceScreen extends ConsumerWidget {
  const GroupBalanceScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(groupBalanceProvider(groupId));
    final groupAsync = ref.watch(groupDetailProvider(groupId));

    final memberNames = groupAsync.valueOrNull?.members
            .fold<Map<String, String>>({}, (map, m) {
          map[m.userId] = m.displayName;
          return map;
        }) ??
        {};

    return Scaffold(
      appBar: AppBar(
        title: groupAsync.when(
          data: (g) => Text('${g.name} Balance'),
          loading: () => const Text('Group Balance'),
          error: (_, __) => const Text('Group Balance'),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/groups/$groupId/settlement'),
        icon: const Icon(Icons.handshake_outlined),
        label: const Text('Settle Up'),
      ),
      body: AsyncValueWidget(
        value: balanceAsync,
        onRetry: () => ref.invalidate(groupBalanceProvider(groupId)),
        data: (balance) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(groupBalanceProvider(groupId));
            ref.invalidate(groupDetailProvider(groupId));
          },
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              GroupBalanceCard(
                balance: balance,
                memberNames: memberNames,
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}
