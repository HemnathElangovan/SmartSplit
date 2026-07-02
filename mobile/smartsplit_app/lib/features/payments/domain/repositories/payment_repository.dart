import 'package:smartsplit_app/features/payments/domain/entities/payment.dart';

abstract class PaymentRepository {
  Future<List<Payment>> listPayments({String? status});

  Future<FinancialHistory> getFinancialHistory();

  Future<PaymentDetail> getPayment(String id);

  Future<Payment> createPayment({
    required String receiverId,
    required double amount,
    required String paymentMethod,
    String? currency,
    String? groupId,
    String? settlementId,
    String? settlementTransactionId,
    String? description,
    double? beforeBalance,
  });

  Future<Payment> completePayment(String id, {double? amount, double? afterBalance});

  Future<Payment> cancelPayment(String id, {String? note});
}
