import 'package:smartsplit_app/core/network/json_utils.dart';

class ExpenseGroup {
  final String id;
  final String name;
  final String? description;
  final String inviteCode;
  final String defaultCurrency;
  final bool simplifyDebts;
  final bool allowMemberInvites;
  final int memberCount;
  final String? myRole;
  final DateTime? createdAt;

  const ExpenseGroup({
    required this.id,
    required this.name,
    this.description,
    required this.inviteCode,
    required this.defaultCurrency,
    this.simplifyDebts = false,
    this.allowMemberInvites = true,
    this.memberCount = 0,
    this.myRole,
    this.createdAt,
  });

  factory ExpenseGroup.fromJson(Map<String, dynamic> json) {
    return ExpenseGroup(
      id: JsonUtils.readString(json['id']),
      name: JsonUtils.readString(json['name']),
      description: JsonUtils.readNullableString(json['description']),
      inviteCode: JsonUtils.readString(json['inviteCode']),
      defaultCurrency:
          JsonUtils.readString(json['defaultCurrency'], fallback: 'USD'),
      simplifyDebts: JsonUtils.readBool(json['simplifyDebts']),
      allowMemberInvites: JsonUtils.readBool(json['allowMemberInvites'],
          fallback: true),
      memberCount: JsonUtils.readInt(json['memberCount']),
      myRole: JsonUtils.readNullableString(json['myRole']),
      createdAt: JsonUtils.readDateTime(json['createdAt']),
    );
  }
}

class GroupDetail extends ExpenseGroup {
  final String? createdBy;
  final DateTime? updatedAt;
  final List<GroupMember> members;

  const GroupDetail({
    required super.id,
    required super.name,
    super.description,
    required super.inviteCode,
    required super.defaultCurrency,
    super.simplifyDebts,
    super.allowMemberInvites,
    super.memberCount,
    super.myRole,
    super.createdAt,
    this.createdBy,
    this.updatedAt,
    this.members = const [],
  });

  factory GroupDetail.fromJson(Map<String, dynamic> json) {
    final members = (json['members'] as List<dynamic>?)
            ?.map((e) => GroupMember.fromJson(JsonUtils.readMap(e)))
            .toList() ??
        [];
    return GroupDetail(
      id: JsonUtils.readString(json['id']),
      name: JsonUtils.readString(json['name']),
      description: JsonUtils.readNullableString(json['description']),
      inviteCode: JsonUtils.readString(json['inviteCode']),
      defaultCurrency:
          JsonUtils.readString(json['defaultCurrency'], fallback: 'USD'),
      simplifyDebts: JsonUtils.readBool(json['simplifyDebts']),
      allowMemberInvites: JsonUtils.readBool(json['allowMemberInvites'],
          fallback: true),
      memberCount: JsonUtils.readInt(json['memberCount'],
          fallback: members.length),
      myRole: JsonUtils.readNullableString(json['myRole']),
      createdAt: JsonUtils.readDateTime(json['createdAt']),
      createdBy: JsonUtils.readNullableString(json['createdBy']),
      updatedAt: JsonUtils.readDateTime(json['updatedAt']),
      members: members,
    );
  }
}

class GroupMember {
  final String id;
  final String userId;
  final String displayName;
  final String? email;
  final String? avatarUrl;
  final String role;
  final DateTime? joinedAt;

  const GroupMember({
    required this.id,
    required this.userId,
    required this.displayName,
    this.email,
    this.avatarUrl,
    required this.role,
    this.joinedAt,
  });

  factory GroupMember.fromJson(Map<String, dynamic> json) {
    return GroupMember(
      id: JsonUtils.readString(json['id']),
      userId: JsonUtils.readString(json['userId']),
      displayName: JsonUtils.readString(json['displayName']),
      email: JsonUtils.readNullableString(json['email']),
      avatarUrl: JsonUtils.readNullableString(json['avatarUrl']),
      role: JsonUtils.readString(json['role'], fallback: 'MEMBER'),
      joinedAt: JsonUtils.readDateTime(json['joinedAt']),
    );
  }
}

class GroupInvitation {
  final String id;
  final String groupId;
  final String groupName;
  final String inviterId;
  final String inviteeId;
  final String? inviteeDisplayName;
  final String? inviteeEmail;
  final String status;
  final String? message;
  final DateTime? createdAt;

  const GroupInvitation({
    required this.id,
    required this.groupId,
    required this.groupName,
    required this.inviterId,
    required this.inviteeId,
    this.inviteeDisplayName,
    this.inviteeEmail,
    required this.status,
    this.message,
    this.createdAt,
  });

  factory GroupInvitation.fromJson(Map<String, dynamic> json) {
    return GroupInvitation(
      id: JsonUtils.readString(json['id']),
      groupId: JsonUtils.readString(json['groupId']),
      groupName: JsonUtils.readString(json['groupName']),
      inviterId: JsonUtils.readString(json['inviterId']),
      inviteeId: JsonUtils.readString(json['inviteeId']),
      inviteeDisplayName:
          JsonUtils.readNullableString(json['inviteeDisplayName']),
      inviteeEmail: JsonUtils.readNullableString(json['inviteeEmail']),
      status: JsonUtils.readString(json['status'], fallback: 'PENDING'),
      message: JsonUtils.readNullableString(json['message']),
      createdAt: JsonUtils.readDateTime(json['createdAt']),
    );
  }
}
