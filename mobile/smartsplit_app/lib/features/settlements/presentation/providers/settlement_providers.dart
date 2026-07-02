import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartsplit_app/core/network/dio_client.dart';
import 'package:smartsplit_app/features/settlements/data/datasources/settlement_remote_datasource.dart';
import 'package:smartsplit_app/features/settlements/data/repositories/settlement_repository_impl.dart';
import 'package:smartsplit_app/features/settlements/domain/entities/settlement.dart';
import 'package:smartsplit_app/features/settlements/domain/repositories/settlement_repository.dart';

final settlementRepositoryProvider = Provider<SettlementRepository>((ref) {
  return SettlementRepositoryImpl(
    SettlementRemoteDataSource(ref.watch(dioProvider)),
  );
});

final settlementPreviewProvider = FutureProvider.autoDispose
    .family<SettlementPreview, String>((ref, groupId) async {
  final repo = ref.watch(settlementRepositoryProvider);
  return repo.previewSettlement(groupId: groupId);
});

class SettlementController extends StateNotifier<AsyncValue<SettlementSummary?>> {
  SettlementController(this._repository) : super(const AsyncData(null));

  final SettlementRepository _repository;

  Future<SettlementSummary?> createAndConfirm({
    required String groupId,
  }) async {
    state = const AsyncLoading();
    SettlementSummary? result;
    state = await AsyncValue.guard(() async {
      final created = await _repository.createSettlement(groupId: groupId);
      result = await _repository.confirmSettlement(created.id);
      return result;
    });
    return state.hasError ? null : result;
  }
}

final settlementControllerProvider = StateNotifierProvider.autoDispose<
    SettlementController, AsyncValue<SettlementSummary?>>((ref) {
  return SettlementController(ref.watch(settlementRepositoryProvider));
});
