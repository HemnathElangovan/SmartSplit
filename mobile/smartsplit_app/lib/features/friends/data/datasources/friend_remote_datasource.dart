import 'package:dio/dio.dart';
import 'package:smartsplit_app/core/network/api_helpers.dart';
import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/friends/domain/entities/friend.dart';
import 'package:smartsplit_app/features/friends/domain/entities/friend_request.dart';

class FriendRemoteDataSource {
  FriendRemoteDataSource(this._dio);

  final Dio _dio;

  Future<PageResponse<Friend>> listFriends({int page = 0, int size = 20}) async {
    final response = await _dio.get(
      '/api/v1/friends',
      queryParameters: {'page': page, 'size': size},
    );
    return parsePageData(response.data, Friend.fromJson);
  }

  Future<PageResponse<Friend>> searchFriends(
    String query, {
    int page = 0,
    int size = 20,
  }) async {
    final response = await _dio.get(
      '/api/v1/friends/search',
      queryParameters: {'q': query, 'page': page, 'size': size},
    );
    return parsePageData(response.data, Friend.fromJson);
  }

  Future<List<FriendRequest>> pendingRequests() async {
    final response = await _dio.get('/api/v1/friends/requests/pending');
    return parseListData(response.data, FriendRequest.fromJson);
  }

  Future<FriendRequest> sendRequest({
    required String friendUserId,
    required String friendDisplayName,
    String? friendEmail,
    String? friendAvatarUrl,
    String? message,
  }) async {
    final response = await _dio.post(
      '/api/v1/friends/request',
      data: {
        'friendUserId': friendUserId,
        'friendDisplayName': friendDisplayName,
        if (friendEmail != null) 'friendEmail': friendEmail,
        if (friendAvatarUrl != null) 'friendAvatarUrl': friendAvatarUrl,
        if (message != null) 'message': message,
      },
    );
    return parseData(response.data, FriendRequest.fromJson);
  }

  Future<Friend> acceptRequest({
    required String requestId,
    required String senderDisplayName,
    required String myDisplayName,
    String? senderEmail,
    String? senderAvatarUrl,
    String? myEmail,
    String? myAvatarUrl,
  }) async {
    final response = await _dio.put(
      '/api/v1/friends/request/$requestId/accept',
      data: {
        'senderDisplayName': senderDisplayName,
        'myDisplayName': myDisplayName,
        if (senderEmail != null) 'senderEmail': senderEmail,
        if (senderAvatarUrl != null) 'senderAvatarUrl': senderAvatarUrl,
        if (myEmail != null) 'myEmail': myEmail,
        if (myAvatarUrl != null) 'myAvatarUrl': myAvatarUrl,
      },
    );
    return parseData(response.data, Friend.fromJson);
  }

  Future<FriendRequest> rejectRequest(String requestId) async {
    final response =
        await _dio.put('/api/v1/friends/request/$requestId/reject');
    return parseData(response.data, FriendRequest.fromJson);
  }

  Future<void> removeFriend(String friendUserId) async {
    final response = await _dio.delete('/api/v1/friends/$friendUserId');
    parseVoidData(response.data);
  }
}
