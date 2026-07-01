import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/groups/data/datasources/group_remote_datasource.dart';
import 'package:smartsplit_app/features/groups/domain/entities/group.dart';
import 'package:smartsplit_app/features/groups/domain/repositories/group_repository.dart';

class GroupRepositoryImpl implements GroupRepository {
  GroupRepositoryImpl(this._remote);

  final GroupRemoteDataSource _remote;

  @override
  Future<PageResponse<ExpenseGroup>> listGroups({int page = 0, int size = 20}) =>
      _remote.listGroups(page: page, size: size);

  @override
  Future<GroupDetail> getGroup(String id) => _remote.getGroup(id);

  @override
  Future<ExpenseGroup> createGroup({
    required String name,
    String? description,
    String defaultCurrency = 'USD',
    bool? simplifyDebts,
    bool? allowMemberInvites,
    required String myDisplayName,
    String? myEmail,
    String? myAvatarUrl,
  }) =>
      _remote.createGroup(
        name: name,
        description: description,
        defaultCurrency: defaultCurrency,
        simplifyDebts: simplifyDebts,
        allowMemberInvites: allowMemberInvites,
        myDisplayName: myDisplayName,
        myEmail: myEmail,
        myAvatarUrl: myAvatarUrl,
      );

  @override
  Future<ExpenseGroup> updateGroup(
    String id, {
    required String name,
    String? description,
    String? defaultCurrency,
    bool? simplifyDebts,
    bool? allowMemberInvites,
  }) =>
      _remote.updateGroup(
        id,
        name: name,
        description: description,
        defaultCurrency: defaultCurrency,
        simplifyDebts: simplifyDebts,
        allowMemberInvites: allowMemberInvites,
      );

  @override
  Future<void> deleteGroup(String id) => _remote.deleteGroup(id);

  @override
  Future<List<GroupMember>> listMembers(String groupId) =>
      _remote.listMembers(groupId);

  @override
  Future<GroupInvitation> inviteMember(
    String groupId, {
    required String userId,
    required String displayName,
    String? email,
    String? message,
  }) =>
      _remote.inviteMember(
        groupId,
        userId: userId,
        displayName: displayName,
        email: email,
        message: message,
      );

  @override
  Future<void> removeMember(String groupId, String userId) =>
      _remote.removeMember(groupId, userId);

  @override
  Future<void> leaveGroup(String groupId) => _remote.leaveGroup(groupId);

  @override
  Future<List<GroupInvitation>> pendingInvitations() =>
      _remote.pendingInvitations();

  @override
  Future<GroupMember> acceptInvitation(String invitationId) =>
      _remote.acceptInvitation(invitationId);

  @override
  Future<GroupInvitation> rejectInvitation(String invitationId) =>
      _remote.rejectInvitation(invitationId);
}
