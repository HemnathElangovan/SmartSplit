import 'package:smartsplit_app/features/balances/domain/entities/balance.dart';

abstract class BalanceRepository {
  Future<PersonalBalance> getPersonalBalance();
  Future<List<FriendBalance>> getFriendBalances();
  Future<FriendBalance> getFriendBalance(String friendUserId);
  Future<GroupBalance> getGroupBalance(String groupId);
}
