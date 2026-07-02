import 'package:dio/dio.dart';
import 'package:smartsplit_app/core/network/api_helpers.dart';
import 'package:smartsplit_app/features/payments/domain/entities/payment.dart';

class PaymentRemoteDataSource {
  PaymentRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<Payment>> listPayments({String? status}) async {
    final response = await _dio.get(
      '/api/v1/payments',
      queryParameters: status != null ? {'status': status} : null,
    );
    return parseListData(response.data, Payment.fromJson);
  }

  Future<FinancialHistory> getFinancialHistory() async {
    final response = await _dio.get('/api/v1/payments/history');
    return parseData(response.data, FinancialHistory.fromJson);
  }

  Future<PaymentDetail> getPayment(String id) async {
    final response = await _dio.get('/api/v1/payments/$id');
    return parseData(response.data, PaymentDetail.fromJson);
  }

  Future<Payment> createPayment(Map<String, dynamic> body) async {
    final response = await _dio.post('/api/v1/payments', data: body);
    return parseData(response.data, Payment.fromJson);
  }

  Future<Payment> completePayment(String id, Map<String, dynamic> body) async {
    final response =
        await _dio.post('/api/v1/payments/$id/complete', data: body);
    return parseData(response.data, Payment.fromJson);
  }

  Future<Payment> cancelPayment(String id, {String? note}) async {
    final response = await _dio.post(
      '/api/v1/payments/$id/cancel',
      data: note != null ? {'note': note} : {},
    );
    return parseData(response.data, Payment.fromJson);
  }
}
