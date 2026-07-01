import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartsplit_app/core/network/dio_client.dart';
import 'package:smartsplit_app/features/balances/data/datasources/balance_remote_datasource.dart';
import 'package:smartsplit_app/features/balances/data/repositories/balance_repository_impl.dart';
import 'package:smartsplit_app/features/balances/domain/entities/balance.dart';
import 'package:smartsplit_app/features/balances/domain/repositories/balance_repository.dart';

final balanceRepositoryProvider = Provider<BalanceRepository>((ref) {
  return BalanceRepositoryImpl(
    BalanceRemoteDataSource(ref.watch(dioProvider)),
  );
});

final personalBalanceProvider =
    FutureProvider.autoDispose<PersonalBalance>((ref) async {
  final repo = ref.watch(balanceRepositoryProvider);
  return repo.getPersonalBalance();
});

final friendBalancesProvider =
    FutureProvider.autoDispose<List<FriendBalance>>((ref) async {
  final repo = ref.watch(balanceRepositoryProvider);
  return repo.getFriendBalances();
});

final friendBalanceProvider =
    FutureProvider.autoDispose.family<FriendBalance, String>((ref, userId) async {
  final repo = ref.watch(balanceRepositoryProvider);
  return repo.getFriendBalance(userId);
});

final groupBalanceProvider =
    FutureProvider.autoDispose.family<GroupBalance, String>((ref, groupId) async {
  final repo = ref.watch(balanceRepositoryProvider);
  return repo.getGroupBalance(groupId);
});
