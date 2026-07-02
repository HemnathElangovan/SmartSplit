import 'package:flutter/material.dart';
import 'package:smartsplit_app/core/users/user_profile.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';
import 'package:smartsplit_app/features/expenses/presentation/widgets/bill_summary_card.dart';
import 'package:smartsplit_app/features/groups/domain/entities/group.dart';

class SplitPreviewCard extends StatelessWidget {
  const SplitPreviewCard({
    super.key,
    required this.calculation,
    this.members = const [],
    this.splitType,
  });

  final BillCalculation calculation;
  final List<GroupMember> members;
  final SplitType? splitType;

  String _displayName(String userId) {
    final member = members.where((m) => m.userId == userId).firstOrNull;
    return member?.displayName ?? ResolvedUserProfile.unknownLabel;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = currencyFormat(calculation.currency);
    final type = splitType ?? calculation.splitType;

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.pie_chart_outline, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Split Preview',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Chip(
                  label: Text(
                    type.toApiValue(),
                    style: theme.textTheme.labelSmall,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...calculation.participantShares.asMap().entries.map((entry) {
              final share = entry.value;
              final fraction = calculation.grandTotal > 0
                  ? share.shareAmount / calculation.grandTotal
                  : 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          child: Text(
                            _displayName(share.userId).characters.first
                                .toUpperCase(),
                            style: theme.textTheme.labelSmall,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _displayName(share.userId),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                '${(fraction * 100).toStringAsFixed(1)}%',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          currency.format(share.shareAmount),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: fraction.clamp(0.0, 1.0),
                        minHeight: 4,
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
