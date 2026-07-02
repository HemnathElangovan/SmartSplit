import 'package:flutter/material.dart';
import 'package:smartsplit_app/features/payments/domain/entities/payment.dart';
import 'package:smartsplit_app/features/payments/presentation/widgets/payment_status_chip.dart';

class PaymentTile extends StatelessWidget {
  const PaymentTile({
    super.key,
    required this.payment,
    this.onTap,
  });

  final Payment payment;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(
            payment.isPaid ? Icons.check : Icons.payments_outlined,
            size: 20,
          ),
        ),
        title: Text(
          '${payment.currency} ${payment.amount.toStringAsFixed(2)}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${payment.paymentMethod} • To ${payment.receiverId}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: PaymentStatusChip(status: payment.status),
        onTap: onTap,
      ),
    );
  }
}
