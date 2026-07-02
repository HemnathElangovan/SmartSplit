import 'package:dio/dio.dart';
import 'package:smartsplit_app/core/network/api_helpers.dart';
import 'package:smartsplit_app/features/settlements/domain/entities/settlement.dart';

class SettlementRemoteDataSource {
  SettlementRemoteDataSource(this._dio);

  final Dio _dio;

  Future<SettlementPreview> previewSettlement({
    required String groupId,
    String algorithm = 'MINIMUM_CASH_FLOW',
  }) async {
    final response = await _dio.post(
      '/api/v1/settlements/preview',
      data: {'groupId': groupId, 'algorithm': algorithm},
    );
    return parseData(response.data, SettlementPreview.fromJson);
  }

  Future<SettlementSummary> createSettlement({
    required String groupId,
    String algorithm = 'MINIMUM_CASH_FLOW',
  }) async {
    final response = await _dio.post(
      '/api/v1/settlements/create',
      data: {'groupId': groupId, 'algorithm': algorithm},
    );
    return parseData(response.data, SettlementSummary.fromJson);
  }

  Future<SettlementSummary> confirmSettlement(String id) async {
    final response = await _dio.post('/api/v1/settlements/$id/confirm');
    return parseData(response.data, SettlementSummary.fromJson);
  }

  Future<SettlementSummary> cancelSettlement(String id) async {
    final response = await _dio.post('/api/v1/settlements/$id/cancel');
    return parseData(response.data, SettlementSummary.fromJson);
  }
}
