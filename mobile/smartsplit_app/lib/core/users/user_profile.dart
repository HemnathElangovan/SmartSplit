import 'package:smartsplit_app/features/auth/domain/entities/user.dart';
import 'package:smartsplit_app/features/friends/domain/entities/friend.dart';
import 'package:smartsplit_app/features/groups/domain/entities/group.dart';

class ResolvedUserProfile {
  const ResolvedUserProfile({
    required this.userId,
    required this.displayName,
    this.username,
    this.avatarUrl,
    this.isUnknown = false,
  });

  final String userId;
  final String displayName;
  final String? username;
  final String? avatarUrl;
  final bool isUnknown;

  static const unknownLabel = 'Unknown User';

  factory ResolvedUserProfile.fromUser(User user) {
    return ResolvedUserProfile(
      userId: user.id,
      displayName: user.displayName,
      username: _usernameFromEmail(user.email),
      avatarUrl: user.avatarUrl,
    );
  }

  factory ResolvedUserProfile.fromFriend(Friend friend) {
    return ResolvedUserProfile(
      userId: friend.friendUserId,
      displayName: friend.displayName,
      username: _usernameFromEmail(friend.email),
      avatarUrl: friend.avatarUrl,
    );
  }

  factory ResolvedUserProfile.fromGroupMember(GroupMember member) {
    return ResolvedUserProfile(
      userId: member.userId,
      displayName: member.displayName,
      username: _usernameFromEmail(member.email),
      avatarUrl: member.avatarUrl,
    );
  }

  factory ResolvedUserProfile.unknown(String userId) {
    return ResolvedUserProfile(
      userId: userId,
      displayName: unknownLabel,
      isUnknown: true,
    );
  }

  static String? _usernameFromEmail(String? email) {
    if (email == null || !email.contains('@')) return null;
    return email.split('@').first;
  }

  String? get formattedUsername {
    if (username == null || username!.isEmpty) return null;
    return username!.startsWith('@') ? username : '@$username';
  }
}

class UserProfileLookupRequest {
  const UserProfileLookupRequest({
    required this.userIds,
    this.groupId,
  });

  final List<String> userIds;
  final String? groupId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfileLookupRequest &&
          groupId == other.groupId &&
          _listEquals(userIds, other.userIds);

  @override
  int get hashCode => Object.hash(groupId, Object.hashAll(userIds));

  static bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
