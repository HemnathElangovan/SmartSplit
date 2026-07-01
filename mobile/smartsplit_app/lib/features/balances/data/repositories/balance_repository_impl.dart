import 'package:smartsplit_app/features/balances/data/datasources/balance_remote_datasource.dart';
import 'package:smartsplit_app/features/balances/domain/entities/balance.dart';
import 'package:smartsplit_app/features/balances/domain/repositories/balance_repository.dart';

class BalanceRepositoryImpl implements BalanceRepository {
  BalanceRepositoryImpl(this._remote);

  final BalanceRemoteDataSource _remote;

  @override
  Future<PersonalBalance> getPersonalBalance() =>
      _remote.getPersonalBalance();

  @override
  Future<List<FriendBalance>> getFriendBalances() =>
      _remote.getFriendBalances();

  @override
  Future<FriendBalance> getFriendBalance(String friendUserId) =>
      _remote.getFriendBalance(friendUserId);

  @override
  Future<GroupBalance> getGroupBalance(String groupId) =>
      _remote.getGroupBalance(groupId);
}
