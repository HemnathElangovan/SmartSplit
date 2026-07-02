import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartsplit_app/core/network/dio_client.dart';
import 'package:smartsplit_app/features/payments/data/datasources/payment_remote_datasource.dart';
import 'package:smartsplit_app/features/payments/data/repositories/payment_repository_impl.dart';
import 'package:smartsplit_app/features/payments/domain/entities/payment.dart';
import 'package:smartsplit_app/features/payments/domain/repositories/payment_repository.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepositoryImpl(
    PaymentRemoteDataSource(ref.watch(dioProvider)),
  );
});

final paymentsListProvider =
    FutureProvider.autoDispose<List<Payment>>((ref) async {
  final repo = ref.watch(paymentRepositoryProvider);
  return repo.listPayments();
});

final financialHistoryProvider =
    FutureProvider.autoDispose<FinancialHistory>((ref) async {
  final repo = ref.watch(paymentRepositoryProvider);
  return repo.getFinancialHistory();
});

final paymentDetailProvider =
    FutureProvider.autoDispose.family<PaymentDetail, String>((ref, id) async {
  final repo = ref.watch(paymentRepositoryProvider);
  return repo.getPayment(id);
});

class PaymentController extends StateNotifier<AsyncValue<void>> {
  PaymentController(this._repo) : super(const AsyncData(null));

  final PaymentRepository _repo;

  Future<Payment> completePayment(String id, {double? afterBalance}) async {
    state = const AsyncLoading();
    try {
      final payment =
          await _repo.completePayment(id, afterBalance: afterBalance);
      state = const AsyncData(null);
      return payment;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<Payment> cancelPayment(String id, {String? note}) async {
    state = const AsyncLoading();
    try {
      final payment = await _repo.cancelPayment(id, note: note);
      state = const AsyncData(null);
      return payment;
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

final paymentControllerProvider =
    StateNotifierProvider<PaymentController, AsyncValue<void>>((ref) {
  return PaymentController(ref.watch(paymentRepositoryProvider));
});
