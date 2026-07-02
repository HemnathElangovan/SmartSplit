import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smartsplit_app/core/users/user_profile.dart';
import 'package:smartsplit_app/features/expenses/domain/entities/expense.dart';

NumberFormat currencyFormat(String currency) {
  return NumberFormat.currency(
    name: currency,
    symbol: _currencySymbol(currency),
  );
}

String _currencySymbol(String currency) {
  switch (currency.toUpperCase()) {
    case 'USD':
      return '\$';
    case 'EUR':
      return '€';
    case 'GBP':
      return '£';
    case 'INR':
      return '₹';
    default:
      return currency;
  }
}

class BillSummaryCard extends StatelessWidget {
  const BillSummaryCard({
    super.key,
    required this.calculation,
    this.showShares = false,
    this.animate = true,
    this.userProfiles = const {},
  });

  final BillCalculation calculation;
  final bool showShares;
  final bool animate;
  final Map<String, ResolvedUserProfile> userProfiles;

  String _displayName(String userId) {
    return userProfiles[userId]?.displayName ?? ResolvedUserProfile.unknownLabel;
  }

  @override
  Widget build(BuildContext context) {
    final currency = currencyFormat(calculation.currency);
    final theme = Theme.of(context);

    Widget row(String label, double amount, {bool isTotal = false}) {
      final style = isTotal
          ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)
          : theme.textTheme.bodyMedium;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: style),
            Text(currency.format(amount), style: style),
          ],
        ),
      );
    }

    final content = Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Bill Summary',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            row('Subtotal', calculation.subtotal),
            if (calculation.tax > 0) row('Tax', calculation.tax),
            if (calculation.discount > 0)
              row('Discount', -calculation.discount),
            if (calculation.serviceCharge > 0)
              row('Service Charge', calculation.serviceCharge),
            if (calculation.tip > 0) row('Tip', calculation.tip),
            const Divider(height: 16),
            row('Grand Total', calculation.grandTotal, isTotal: true),
            if (showShares && calculation.participantShares.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Per Person',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              ...calculation.participantShares.map(
                (share) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _displayName(share.userId),
                        style: theme.textTheme.bodySmall,
                      ),
                      Text(
                        currency.format(share.shareAmount),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    if (!animate) return content;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.95, end: 1),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      builder: (context, scale, child) => Transform.scale(
        scale: scale,
        child: child,
      ),
      child: content,
    );
  }
}
