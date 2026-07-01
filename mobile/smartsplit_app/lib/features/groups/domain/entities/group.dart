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
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      inviteCode: json['inviteCode'] as String? ?? '',
      defaultCurrency: json['defaultCurrency'] as String? ?? 'USD',
      simplifyDebts: json['simplifyDebts'] as bool? ?? false,
      allowMemberInvites: json['allowMemberInvites'] as bool? ?? true,
      memberCount: (json['memberCount'] as num?)?.toInt() ?? 0,
      myRole: json['myRole'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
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
            ?.map((e) => GroupMember.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    return GroupDetail(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      inviteCode: json['inviteCode'] as String? ?? '',
      defaultCurrency: json['defaultCurrency'] as String? ?? 'USD',
      simplifyDebts: json['simplifyDebts'] as bool? ?? false,
      allowMemberInvites: json['allowMemberInvites'] as bool? ?? true,
      memberCount: (json['memberCount'] as num?)?.toInt() ?? members.length,
      myRole: json['myRole'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      createdBy: json['createdBy'] as String?,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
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
      id: json['id'] as String,
      userId: json['userId'] as String,
      displayName: json['displayName'] as String,
      email: json['email'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      role: json['role'] as String? ?? 'MEMBER',
      joinedAt: json['joinedAt'] != null
          ? DateTime.parse(json['joinedAt'] as String)
          : null,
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
      id: json['id'] as String,
      groupId: json['groupId'] as String,
      groupName: json['groupName'] as String,
      inviterId: json['inviterId'] as String,
      inviteeId: json['inviteeId'] as String,
      inviteeDisplayName: json['inviteeDisplayName'] as String?,
      inviteeEmail: json['inviteeEmail'] as String?,
      status: json['status'] as String? ?? 'PENDING',
      message: json['message'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }
}
