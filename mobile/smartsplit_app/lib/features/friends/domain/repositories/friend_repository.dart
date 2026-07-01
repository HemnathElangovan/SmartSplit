import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/friends/domain/entities/friend.dart';
import 'package:smartsplit_app/features/friends/domain/entities/friend_request.dart';

abstract class FriendRepository {
  Future<PageResponse<Friend>> listFriends({int page = 0, int size = 20});
  Future<PageResponse<Friend>> searchFriends(String query,
      {int page = 0, int size = 20});
  Future<List<FriendRequest>> pendingRequests();
  Future<FriendRequest> sendRequest({
    required String friendUserId,
    required String friendDisplayName,
    String? friendEmail,
    String? friendAvatarUrl,
    String? message,
  });
  Future<Friend> acceptRequest({
    required String requestId,
    required String senderDisplayName,
    required String myDisplayName,
    String? senderEmail,
    String? senderAvatarUrl,
    String? myEmail,
    String? myAvatarUrl,
  });
  Future<FriendRequest> rejectRequest(String requestId);
  Future<void> removeFriend(String friendUserId);
}
