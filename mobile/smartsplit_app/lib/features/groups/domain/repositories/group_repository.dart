import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/groups/domain/entities/group.dart';

abstract class GroupRepository {
  Future<PageResponse<ExpenseGroup>> listGroups({int page = 0, int size = 20});
  Future<GroupDetail> getGroup(String id);
  Future<ExpenseGroup> createGroup({
    required String name,
    String? description,
    String defaultCurrency,
    bool? simplifyDebts,
    bool? allowMemberInvites,
    required String myDisplayName,
    String? myEmail,
    String? myAvatarUrl,
  });
  Future<ExpenseGroup> updateGroup(
    String id, {
    required String name,
    String? description,
    String? defaultCurrency,
    bool? simplifyDebts,
    bool? allowMemberInvites,
  });
  Future<void> deleteGroup(String id);
  Future<List<GroupMember>> listMembers(String groupId);
  Future<GroupInvitation> inviteMember(
    String groupId, {
    required String userId,
    required String displayName,
    String? email,
    String? message,
  });
  Future<void> removeMember(String groupId, String userId);
  Future<void> leaveGroup(String groupId);
  Future<List<GroupInvitation>> pendingInvitations();
  Future<GroupMember> acceptInvitation(String invitationId);
  Future<GroupInvitation> rejectInvitation(String invitationId);
}
