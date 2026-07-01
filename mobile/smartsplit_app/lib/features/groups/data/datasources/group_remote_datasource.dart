import 'package:dio/dio.dart';
import 'package:smartsplit_app/core/network/api_helpers.dart';
import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/groups/domain/entities/group.dart';

class GroupRemoteDataSource {
  GroupRemoteDataSource(this._dio);

  final Dio _dio;

  Future<PageResponse<ExpenseGroup>> listGroups({
    int page = 0,
    int size = 20,
  }) async {
    final response = await _dio.get(
      '/api/v1/groups',
      queryParameters: {'page': page, 'size': size},
    );
    return parsePageData(response.data, ExpenseGroup.fromJson);
  }

  Future<GroupDetail> getGroup(String id) async {
    final response = await _dio.get('/api/v1/groups/$id');
    return parseData(response.data, GroupDetail.fromJson);
  }

  Future<ExpenseGroup> createGroup({
    required String name,
    String? description,
    String defaultCurrency = 'USD',
    bool? simplifyDebts,
    bool? allowMemberInvites,
    required String myDisplayName,
    String? myEmail,
    String? myAvatarUrl,
  }) async {
    final response = await _dio.post(
      '/api/v1/groups',
      data: {
        'name': name,
        if (description != null) 'description': description,
        'defaultCurrency': defaultCurrency,
        if (simplifyDebts != null) 'simplifyDebts': simplifyDebts,
        if (allowMemberInvites != null) 'allowMemberInvites': allowMemberInvites,
        'myDisplayName': myDisplayName,
        if (myEmail != null) 'myEmail': myEmail,
        if (myAvatarUrl != null) 'myAvatarUrl': myAvatarUrl,
      },
    );
    return parseData(response.data, ExpenseGroup.fromJson);
  }

  Future<ExpenseGroup> updateGroup(
    String id, {
    required String name,
    String? description,
    String? defaultCurrency,
    bool? simplifyDebts,
    bool? allowMemberInvites,
  }) async {
    final response = await _dio.put(
      '/api/v1/groups/$id',
      data: {
        'name': name,
        if (description != null) 'description': description,
        if (defaultCurrency != null) 'defaultCurrency': defaultCurrency,
        if (simplifyDebts != null) 'simplifyDebts': simplifyDebts,
        if (allowMemberInvites != null) 'allowMemberInvites': allowMemberInvites,
      },
    );
    return parseData(response.data, ExpenseGroup.fromJson);
  }

  Future<void> deleteGroup(String id) async {
    final response = await _dio.delete('/api/v1/groups/$id');
    parseVoidData(response.data);
  }

  Future<List<GroupMember>> listMembers(String groupId) async {
    final response = await _dio.get('/api/v1/groups/$groupId/members');
    return parseListData(response.data, GroupMember.fromJson);
  }

  Future<GroupInvitation> inviteMember(
    String groupId, {
    required String userId,
    required String displayName,
    String? email,
    String? message,
  }) async {
    final response = await _dio.post(
      '/api/v1/groups/$groupId/invite',
      data: {
        'userId': userId,
        'displayName': displayName,
        if (email != null) 'email': email,
        if (message != null) 'message': message,
      },
    );
    return parseData(response.data, GroupInvitation.fromJson);
  }

  Future<void> removeMember(String groupId, String userId) async {
    final response =
        await _dio.delete('/api/v1/groups/$groupId/members/$userId');
    parseVoidData(response.data);
  }

  Future<void> leaveGroup(String groupId) async {
    final response = await _dio.post('/api/v1/groups/$groupId/leave');
    parseVoidData(response.data);
  }

  Future<List<GroupInvitation>> pendingInvitations() async {
    final response = await _dio.get('/api/v1/groups/invitations/pending');
    return parseListData(response.data, GroupInvitation.fromJson);
  }

  Future<GroupMember> acceptInvitation(String invitationId) async {
    final response =
        await _dio.put('/api/v1/groups/invitations/$invitationId/accept');
    return parseData(response.data, GroupMember.fromJson);
  }

  Future<GroupInvitation> rejectInvitation(String invitationId) async {
    final response =
        await _dio.put('/api/v1/groups/invitations/$invitationId/reject');
    return parseData(response.data, GroupInvitation.fromJson);
  }
}
