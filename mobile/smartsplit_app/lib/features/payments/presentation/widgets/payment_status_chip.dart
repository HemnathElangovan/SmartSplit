import 'package:flutter/material.dart';

class PaymentStatusChip extends StatelessWidget {
  const PaymentStatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (color, label) = _styleForStatus(status, context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }

  (Color, String) _styleForStatus(String status, BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return switch (status) {
      'PAID' => (Colors.green, 'Paid'),
      'PARTIAL' => (Colors.orange, 'Partial'),
      'PENDING' => (scheme.primary, 'Pending'),
      'CANCELLED' => (scheme.outline, 'Cancelled'),
      'FAILED' => (scheme.error, 'Failed'),
      'EXPIRED' => (scheme.error, 'Expired'),
      _ => (scheme.onSurfaceVariant, status),
    };
  }
}
