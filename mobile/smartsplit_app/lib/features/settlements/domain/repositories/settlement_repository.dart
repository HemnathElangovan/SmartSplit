import 'package:smartsplit_app/features/settlements/domain/entities/settlement.dart';

abstract class SettlementRepository {
  Future<SettlementPreview> previewSettlement({
    required String groupId,
    String algorithm = 'MINIMUM_CASH_FLOW',
  });

  Future<SettlementSummary> createSettlement({
    required String groupId,
    String algorithm = 'MINIMUM_CASH_FLOW',
  });

  Future<SettlementSummary> confirmSettlement(String id);

  Future<SettlementSummary> cancelSettlement(String id);
}
