import 'package:dio/dio.dart';
import 'package:smartsplit_app/core/network/api_helpers.dart';
import 'package:smartsplit_app/features/balances/domain/entities/balance.dart';

class BalanceRemoteDataSource {
  BalanceRemoteDataSource(this._dio);

  final Dio _dio;

  Future<PersonalBalance> getPersonalBalance() async {
    final response = await _dio.get('/api/v1/balances/personal');
    return parseData(response.data, PersonalBalance.fromJson);
  }

  Future<List<FriendBalance>> getFriendBalances() async {
    final response = await _dio.get('/api/v1/balances/friends');
    return parseListData(response.data, FriendBalance.fromJson);
  }

  Future<FriendBalance> getFriendBalance(String friendUserId) async {
    final response =
        await _dio.get('/api/v1/balances/friends/$friendUserId');
    return parseData(response.data, FriendBalance.fromJson);
  }

  Future<GroupBalance> getGroupBalance(String groupId) async {
    final response = await _dio.get('/api/v1/balances/groups/$groupId');
    return parseData(response.data, GroupBalance.fromJson);
  }
}
