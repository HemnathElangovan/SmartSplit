import 'package:smartsplit_app/features/settlements/data/datasources/settlement_remote_datasource.dart';
import 'package:smartsplit_app/features/settlements/domain/entities/settlement.dart';
import 'package:smartsplit_app/features/settlements/domain/repositories/settlement_repository.dart';

class SettlementRepositoryImpl implements SettlementRepository {
  SettlementRepositoryImpl(this._dataSource);

  final SettlementRemoteDataSource _dataSource;

  @override
  Future<SettlementPreview> previewSettlement({
    required String groupId,
    String algorithm = 'MINIMUM_CASH_FLOW',
  }) =>
      _dataSource.previewSettlement(groupId: groupId, algorithm: algorithm);

  @override
  Future<SettlementSummary> createSettlement({
    required String groupId,
    String algorithm = 'MINIMUM_CASH_FLOW',
  }) =>
      _dataSource.createSettlement(groupId: groupId, algorithm: algorithm);

  @override
  Future<SettlementSummary> confirmSettlement(String id) =>
      _dataSource.confirmSettlement(id);

  @override
  Future<SettlementSummary> cancelSettlement(String id) =>
      _dataSource.cancelSettlement(id);
}
