import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smartsplit_app/features/balances/domain/entities/balance.dart';
import 'package:smartsplit_app/features/expenses/presentation/widgets/bill_summary_card.dart';

class PersonalBalanceCard extends StatelessWidget {
  const PersonalBalanceCard({super.key, required this.balance});

  final PersonalBalance balance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = currencyFormat(balance.currency);
    final isPositive = balance.netBalance >= 0;

    return Card(
      elevation: 0,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              theme.colorScheme.primaryContainer,
              theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Balance',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Text(
              currency.format(balance.netBalance.abs()),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isPositive
                    ? theme.colorScheme.primary
                    : theme.colorScheme.error,
              ),
            ),
            Text(
              isPositive ? 'You are owed overall' : 'You owe overall',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _MiniStat(
                    label: 'Owed to you',
                    value: currency.format(balance.totalOwedToMe),
                    icon: Icons.arrow_downward,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MiniStat(
                    label: 'You owe',
                    value: currency.format(balance.totalIOwe),
                    icon: Icons.arrow_upward,
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          Text(value, style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
    );
  }
}

class FriendBalanceTile extends StatelessWidget {
  const FriendBalanceTile({
    super.key,
    required this.balance,
    this.onTap,
  });

  final FriendBalance balance;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = currencyFormat(balance.currency);
    final label = balance.owesMe
        ? 'owes you'
        : balance.iOwe
            ? 'you owe'
            : 'settled';

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Text(
            balance.friendUserId.characters.first.toUpperCase(),
          ),
        ),
        title: Text(
          balance.friendUserId.length > 12
              ? '${balance.friendUserId.substring(0, 12)}…'
              : balance.friendUserId,
        ),
        subtitle: Text(label),
        trailing: Text(
          currency.format(balance.balance.abs()),
          style: theme.textTheme.titleSmall?.copyWith(
            color: balance.owesMe
                ? theme.colorScheme.primary
                : balance.iOwe
                    ? theme.colorScheme.error
                    : null,
            fontWeight: FontWeight.w600,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}

class GroupBalanceCard extends StatelessWidget {
  const GroupBalanceCard({
    super.key,
    required this.balance,
    this.memberNames = const {},
  });

  final GroupBalance balance;
  final Map<String, String> memberNames;

  String _name(String userId) => memberNames[userId] ?? userId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = currencyFormat(balance.currency);
    final isPositive = balance.netBalanceForCurrentUser >= 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Net Balance',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  currency.format(balance.netBalanceForCurrentUser.abs()),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isPositive
                        ? theme.colorScheme.primary
                        : theme.colorScheme.error,
                  ),
                ),
                Text(
                  isPositive ? 'You are owed in this group' : 'You owe in this group',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Debts', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (balance.debts.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('No outstanding debts in this group.'),
            ),
          )
        else
          ...balance.debts.map((debt) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.swap_horiz),
                title: Text(
                  '${_name(debt.debtorId)} → ${_name(debt.creditorId)}',
                ),
                trailing: Text(
                  currency.format(debt.amount),
                  style: theme.textTheme.titleSmall,
                ),
                subtitle: debt.updatedAt != null
                    ? Text(
                        DateFormat.yMMMd().format(debt.updatedAt!),
                        style: theme.textTheme.bodySmall,
                      )
                    : null,
              ),
            );
          }),
      ],
    );
  }
}
