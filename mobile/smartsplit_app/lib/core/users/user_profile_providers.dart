import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartsplit_app/core/users/user_profile.dart';
import 'package:smartsplit_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:smartsplit_app/features/friends/presentation/providers/friend_providers.dart';
import 'package:smartsplit_app/features/groups/presentation/providers/group_providers.dart';

class UserProfileResolver {
  final Map<String, ResolvedUserProfile> _cache = {};

  ResolvedUserProfile? getCached(String userId) => _cache[userId];

  void seed(ResolvedUserProfile profile) {
    _cache[profile.userId] = profile;
  }

  void clearCache() => _cache.clear();

  Future<ResolvedUserProfile> resolve(
    Ref ref,
    String userId, {
    String? groupId,
  }) async {
    final cached = _cache[userId];
    if (cached != null) return cached;

    final authUser = ref.read(authStateProvider).valueOrNull;
    if (authUser != null && authUser.id == userId) {
      final profile = ResolvedUserProfile.fromUser(authUser);
      _cache[userId] = profile;
      return profile;
    }

    try {
      final friendsPage = await ref.read(friendsListProvider.future);
      for (final friend in friendsPage.content) {
        final profile = ResolvedUserProfile.fromFriend(friend);
        _cache[friend.friendUserId] = profile;
        if (friend.friendUserId == userId) {
          return profile;
        }
      }
    } catch (_) {
      // Friends list unavailable; continue with other sources.
    }

    if (groupId != null) {
      try {
        final members = await ref.read(groupMembersProvider(groupId).future);
        for (final member in members) {
          final profile = ResolvedUserProfile.fromGroupMember(member);
          _cache[member.userId] = profile;
          if (member.userId == userId) {
            return profile;
          }
        }
      } catch (_) {
        // Group members unavailable; fall back to unknown profile.
      }
    }

    final unknown = ResolvedUserProfile.unknown(userId);
    _cache[userId] = unknown;
    return unknown;
  }

  Future<Map<String, ResolvedUserProfile>> resolveMany(
    Ref ref,
    List<String> userIds, {
    String? groupId,
  }) async {
    final uniqueIds = userIds.toSet().toList();
    final results = <String, ResolvedUserProfile>{};
    for (final userId in uniqueIds) {
      results[userId] = await resolve(ref, userId, groupId: groupId);
    }
    return results;
  }
}

final userProfileResolverProvider = Provider<UserProfileResolver>((ref) {
  final resolver = UserProfileResolver();
  ref.onDispose(resolver.clearCache);
  return resolver;
});

final resolvedUserProfilesProvider = FutureProvider.autoDispose
    .family<Map<String, ResolvedUserProfile>, UserProfileLookupRequest>(
  (ref, request) async {
    if (request.userIds.isEmpty) return {};
    final resolver = ref.watch(userProfileResolverProvider);
    return resolver.resolveMany(
      ref,
      request.userIds,
      groupId: request.groupId,
    );
  },
);

final resolvedUserProfileProvider = FutureProvider.autoDispose
    .family<ResolvedUserProfile, UserProfileLookupRequest>((ref, request) async {
  if (request.userIds.isEmpty) {
    return ResolvedUserProfile.unknown('');
  }
  final profiles = await ref.watch(resolvedUserProfilesProvider(request).future);
  return profiles[request.userIds.first] ?? ResolvedUserProfile.unknown(request.userIds.first);
});
