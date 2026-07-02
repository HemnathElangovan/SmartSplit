import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartsplit_app/core/theme/app_colors.dart';
import 'package:smartsplit_app/core/theme/app_spacing.dart';
import 'package:smartsplit_app/core/utils/format_utils.dart';
import 'package:smartsplit_app/core/widgets/app_ui_components.dart';
import 'package:smartsplit_app/core/widgets/empty_state.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/groups/presentation/providers/group_providers.dart';
import 'package:smartsplit_app/features/settlements/domain/entities/settlement.dart';
import 'package:smartsplit_app/features/settlements/presentation/providers/settlement_providers.dart';

class SettlementScreen extends ConsumerWidget {
  const SettlementScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupAsync = ref.watch(groupDetailProvider(groupId));
    final previewAsync = ref.watch(settlementPreviewProvider(groupId));
    final controllerState = ref.watch(settlementControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: groupAsync.when(
          data: (g) => Text('Settle · ${g.name}'),
          loading: () => const Text('Settlement'),
          error: (_, __) => const Text('Settlement'),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(settlementPreviewProvider(groupId));
          ref.invalidate(groupDetailProvider(groupId));
        },
        child: AsyncValueWidget(
          value: previewAsync,
          onRetry: () => ref.invalidate(settlementPreviewProvider(groupId)),
          data: (preview) {
            if (preview.transactions.isEmpty) {
              return const EmptyState(
                headline: 'All Settled Up!',
                description:
                    'Everyone in this group is even. No payments needed.',
                icon: Icons.celebration_outlined,
              );
            }
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                _OptimizationSummary(preview: preview),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(title: 'Payment Instructions'),
                const SizedBox(height: AppSpacing.sm),
                ...preview.transactions.map(
                  (tx) => _PaymentFlowCard(
                    transaction: tx,
                    currency: preview.currency,
                    memberNames: groupAsync.valueOrNull?.members
                            .fold<Map<String, String>>({}, (map, m) {
                          map[m.userId] = m.displayName;
                          return map;
                        }) ??
                        {},
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                FilledButton.icon(
                  onPressed: controllerState.isLoading
                      ? null
                      : () => _confirmSettlement(context, ref),
                  icon: controllerState.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check_circle_outline),
                  label: const Text('Confirm Settlement'),
                ),
              ],
            );
          },
          loadingMessage: null,
        ),
      ),
    );
  }

  Future<void> _confirmSettlement(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(settlementControllerProvider.notifier)
        .createAndConfirm(groupId: groupId);
    if (!context.mounted) return;
    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settlement confirmed successfully')),
      );
      ref.invalidate(settlementPreviewProvider(groupId));
      context.pop();
    } else {
      final err = ref.read(settlementControllerProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err?.toString() ?? 'Settlement failed')),
      );
    }
  }
}

class _OptimizationSummary extends StatelessWidget {
  const _OptimizationSummary({required this.preview});

  final SettlementPreview preview;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: 1.5,
          children: [
            GradientStatCard(
              label: 'Before',
              value: '${preview.beforeTransactionCount} txns',
              gradient: AppColors.oweGradient,
              icon: Icons.swap_horiz,
            ),
            GradientStatCard(
              label: 'After',
              value: '${preview.afterTransactionCount} txns',
              gradient: AppColors.owedGradient,
              icon: Icons.trending_down,
            ),
            GradientStatCard(
              label: 'Money Saved',
              value: formatCurrency(preview.moneySaved, preview.currency),
              gradient: AppColors.balanceGradient,
              icon: Icons.savings_outlined,
            ),
            GradientStatCard(
              label: 'Reduced By',
              value:
                  '${preview.beforeTransactionCount - preview.afterTransactionCount}',
              gradient: AppColors.spendingGradient,
              icon: Icons.compress,
            ),
          ],
        ),
      ],
    );
  }
}

class _PaymentFlowCard extends StatelessWidget {
  const _PaymentFlowCard({
    required this.transaction,
    required this.currency,
    required this.memberNames,
  });

  final SettlementTransaction transaction;
  final String currency;
  final Map<String, String> memberNames;

  @override
  Widget build(BuildContext context) {
    final payer = memberNames[transaction.payerId] ??
        'User ${transaction.payerId.substring(0, 6)}';
    final receiver = memberNames[transaction.receiverId] ??
        'User ${transaction.receiverId.substring(0, 6)}';

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            UserAvatar(name: payer, radius: 28),
            const SizedBox(height: AppSpacing.sm),
            Text(
              payer,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Icon(Icons.arrow_downward, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              ),
              child: Text(
                'Pay ${formatCurrency(transaction.amount, currency)}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Icon(Icons.arrow_downward, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: AppSpacing.sm),
            UserAvatar(name: receiver, radius: 28),
            const SizedBox(height: AppSpacing.sm),
            Text(
              receiver,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
