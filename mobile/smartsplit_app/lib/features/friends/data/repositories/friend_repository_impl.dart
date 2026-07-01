import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/friends/data/datasources/friend_remote_datasource.dart';
import 'package:smartsplit_app/features/friends/domain/entities/friend.dart';
import 'package:smartsplit_app/features/friends/domain/entities/friend_request.dart';
import 'package:smartsplit_app/features/friends/domain/repositories/friend_repository.dart';

class FriendRepositoryImpl implements FriendRepository {
  FriendRepositoryImpl(this._remote);

  final FriendRemoteDataSource _remote;

  @override
  Future<PageResponse<Friend>> listFriends({int page = 0, int size = 20}) =>
      _remote.listFriends(page: page, size: size);

  @override
  Future<PageResponse<Friend>> searchFriends(String query,
          {int page = 0, int size = 20}) =>
      _remote.searchFriends(query, page: page, size: size);

  @override
  Future<List<FriendRequest>> pendingRequests() => _remote.pendingRequests();

  @override
  Future<FriendRequest> sendRequest({
    required String friendUserId,
    required String friendDisplayName,
    String? friendEmail,
    String? friendAvatarUrl,
    String? message,
  }) =>
      _remote.sendRequest(
        friendUserId: friendUserId,
        friendDisplayName: friendDisplayName,
        friendEmail: friendEmail,
        friendAvatarUrl: friendAvatarUrl,
        message: message,
      );

  @override
  Future<Friend> acceptRequest({
    required String requestId,
    required String senderDisplayName,
    required String myDisplayName,
    String? senderEmail,
    String? senderAvatarUrl,
    String? myEmail,
    String? myAvatarUrl,
  }) =>
      _remote.acceptRequest(
        requestId: requestId,
        senderDisplayName: senderDisplayName,
        myDisplayName: myDisplayName,
        senderEmail: senderEmail,
        senderAvatarUrl: senderAvatarUrl,
        myEmail: myEmail,
        myAvatarUrl: myAvatarUrl,
      );

  @override
  Future<FriendRequest> rejectRequest(String requestId) =>
      _remote.rejectRequest(requestId);

  @override
  Future<void> removeFriend(String friendUserId) =>
      _remote.removeFriend(friendUserId);
}
