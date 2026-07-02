import 'package:smartsplit_app/features/payments/data/datasources/payment_remote_datasource.dart';
import 'package:smartsplit_app/features/payments/domain/entities/payment.dart';
import 'package:smartsplit_app/features/payments/domain/repositories/payment_repository.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  PaymentRepositoryImpl(this._remote);

  final PaymentRemoteDataSource _remote;

  @override
  Future<List<Payment>> listPayments({String? status}) {
    return _remote.listPayments(status: status);
  }

  @override
  Future<FinancialHistory> getFinancialHistory() {
    return _remote.getFinancialHistory();
  }

  @override
  Future<PaymentDetail> getPayment(String id) {
    return _remote.getPayment(id);
  }

  @override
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
  }) {
    return _remote.createPayment({
      'receiverId': receiverId,
      'amount': amount,
      'paymentMethod': paymentMethod,
      if (currency != null) 'currency': currency,
      if (groupId != null) 'groupId': groupId,
      if (settlementId != null) 'settlementId': settlementId,
      if (settlementTransactionId != null)
        'settlementTransactionId': settlementTransactionId,
      if (description != null) 'description': description,
      if (beforeBalance != null) 'beforeBalance': beforeBalance,
    });
  }

  @override
  Future<Payment> completePayment(String id,
      {double? amount, double? afterBalance}) {
    return _remote.completePayment(id, {
      if (amount != null) 'amount': amount,
      if (afterBalance != null) 'afterBalance': afterBalance,
    });
  }

  @override
  Future<Payment> cancelPayment(String id, {String? note}) {
    return _remote.cancelPayment(id, note: note);
  }
}
