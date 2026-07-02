import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartsplit_app/core/theme/app_spacing.dart';
import 'package:smartsplit_app/core/utils/format_utils.dart';
import 'package:smartsplit_app/core/widgets/loading_error.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';
import 'package:smartsplit_app/features/expenses/presentation/providers/expense_builder_provider.dart';
import 'package:smartsplit_app/features/expenses/presentation/providers/expense_builder_split_config.dart';
import 'package:smartsplit_app/features/groups/domain/entities/group.dart';

class SplitTypeConfigSection extends ConsumerWidget {
  const SplitTypeConfigSection({
    super.key,
    required this.participants,
    required this.onChanged,
  });

  final List<GroupMember> participants;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(expenseBuilderProvider);
    final notifier = ref.read(expenseBuilderProvider.notifier);

    if (participants.isEmpty) {
      return const EmptyView(
        message: 'Select participants to configure the split.',
      );
    }

    switch (state.splitType) {
      case SplitType.equal:
        return Text(
          'The total will be divided equally among ${participants.length} participants.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        );
      case SplitType.custom:
        final total = customShareTotal(participants, state.customShareAmounts);
        final isValid = amountsEqual(total, state.netTotal);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Enter each participant\'s share. Total must equal ${formatCurrency(state.netTotal, state.currency)}.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: AppSpacing.md),
            ...participants.map(
              (member) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: TextFormField(
                  key: ValueKey('custom-${member.userId}'),
                  initialValue: _formatAmount(
                    state.customShareAmounts[member.userId],
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: member.displayName,
                    prefixText: _currencyPrefix(state.currency),
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    notifier.setCustomShareAmount(
                      member.userId,
                      double.tryParse(value),
                    );
                    onChanged();
                  },
                ),
              ),
            ),
            _SummaryRow(
              label: 'Entered total',
              value: formatCurrency(total, state.currency),
              isValid: isValid,
              target: formatCurrency(state.netTotal, state.currency),
            ),
          ],
        );
      case SplitType.percentage:
        final total =
            percentageTotal(participants, state.participantPercentages);
        final isValid = amountsEqual(total, 100);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Enter a percentage for each participant. Total must equal 100%.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: AppSpacing.md),
            ...participants.map(
              (member) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: TextFormField(
                  key: ValueKey('percent-${member.userId}'),
                  initialValue: _formatAmount(
                    state.participantPercentages[member.userId],
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: member.displayName,
                    suffixText: '%',
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    notifier.setParticipantPercentage(
                      member.userId,
                      double.tryParse(value),
                    );
                    onChanged();
                  },
                ),
              ),
            ),
            _SummaryRow(
              label: 'Running total',
              value: '${total.toStringAsFixed(2)}%',
              isValid: isValid,
              target: '100%',
            ),
          ],
        );
      case SplitType.weighted:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Enter a positive whole-number weight for each participant.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: AppSpacing.md),
            ...participants.map(
              (member) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: TextFormField(
                  key: ValueKey('weight-${member.userId}'),
                  initialValue:
                      state.participantWeights[member.userId]?.toString() ??
                          '1',
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: member.displayName,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    final parsed = int.tryParse(value);
                    notifier.setParticipantWeight(member.userId, parsed);
                    onChanged();
                  },
                ),
              ),
            ),
          ],
        );
      case SplitType.itemWise:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Assign each menu item to exactly one participant.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: AppSpacing.md),
            ...state.items.map((item) {
              final itemKey = expenseItemAssignmentKey(item);
              final assignees = state.itemAssignments[itemKey] ?? {};
              return Card(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        '${formatCurrency(item.amount * item.quantity, state.currency)} · Qty ${item.quantity}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: participants.map((member) {
                          final selected =
                              assignees.contains(member.userId);
                          return FilterChip(
                            label: Text(member.displayName),
                            selected: selected,
                            onSelected: (_) {
                              notifier.toggleItemAssignment(
                                itemKey,
                                member.userId,
                              );
                              onChanged();
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
    }
  }

  String? _formatAmount(double? value) {
    if (value == null) return null;
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toString();
  }

  String _currencyPrefix(String currency) {
    switch (currency.toUpperCase()) {
      case 'INR':
        return '₹ ';
      case 'EUR':
        return '€ ';
      case 'GBP':
        return '£ ';
      default:
        return '\$ ';
    }
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.isValid,
    required this.target,
  });

  final String label;
  final String value;
  final bool isValid;
  final String target;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              color: isValid
                  ? theme.colorScheme.primary
                  : theme.colorScheme.error,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            ' / $target',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
