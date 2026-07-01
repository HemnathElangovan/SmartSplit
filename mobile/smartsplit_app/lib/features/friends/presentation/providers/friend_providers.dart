import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartsplit_app/core/network/dio_client.dart';
import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/friends/data/datasources/friend_remote_datasource.dart';
import 'package:smartsplit_app/features/friends/data/datasources/user_search_remote_datasource.dart';
import 'package:smartsplit_app/features/friends/data/repositories/friend_repository_impl.dart';
import 'package:smartsplit_app/features/friends/data/repositories/user_search_repository_impl.dart';
import 'package:smartsplit_app/features/friends/domain/entities/friend.dart';
import 'package:smartsplit_app/features/friends/domain/entities/friend_request.dart';
import 'package:smartsplit_app/features/friends/domain/entities/searchable_user.dart';
import 'package:smartsplit_app/features/friends/domain/repositories/friend_repository.dart';
import 'package:smartsplit_app/features/friends/domain/repositories/user_search_repository.dart';

final friendRepositoryProvider = Provider<FriendRepository>((ref) {
  return FriendRepositoryImpl(
    FriendRemoteDataSource(ref.watch(dioProvider)),
  );
});

final userSearchRepositoryProvider = Provider<UserSearchRepository>((ref) {
  return UserSearchRepositoryImpl(
    UserSearchRemoteDataSource(ref.watch(dioProvider)),
  );
});

final friendsListProvider =
    FutureProvider.autoDispose<PageResponse<Friend>>((ref) async {
  final repo = ref.watch(friendRepositoryProvider);
  return repo.listFriends();
});

final friendsSearchProvider = FutureProvider.autoDispose
    .family<PageResponse<Friend>, String>((ref, query) async {
  if (query.trim().isEmpty) return PageResponse.empty<Friend>();
  final repo = ref.watch(friendRepositoryProvider);
  return repo.searchFriends(query.trim());
});

final userSearchProvider = FutureProvider.autoDispose
    .family<PageResponse<SearchableUser>, String>((ref, query) async {
  final trimmed = query.trim();
  if (trimmed.length < 2) return PageResponse.empty<SearchableUser>();
  final repo = ref.watch(userSearchRepositoryProvider);
  return repo.searchUsers(trimmed);
});

final pendingFriendRequestsProvider =
    FutureProvider.autoDispose<List<FriendRequest>>((ref) async {
  final repo = ref.watch(friendRepositoryProvider);
  return repo.pendingRequests();
});

class FriendController extends StateNotifier<AsyncValue<void>> {
  FriendController(this._repository) : super(const AsyncData(null));

  final FriendRepository _repository;

  Future<void> sendRequest({
    required String friendUserId,
    required String friendDisplayName,
    String? friendEmail,
    String? friendAvatarUrl,
    String? message,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.sendRequest(
        friendUserId: friendUserId,
        friendDisplayName: friendDisplayName,
        friendEmail: friendEmail,
        friendAvatarUrl: friendAvatarUrl,
        message: message,
      ),
    );
  }

  Future<void> acceptRequest({
    required String requestId,
    required String senderDisplayName,
    required String myDisplayName,
    String? senderEmail,
    String? myEmail,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.acceptRequest(
        requestId: requestId,
        senderDisplayName: senderDisplayName,
        myDisplayName: myDisplayName,
        senderEmail: senderEmail,
        myEmail: myEmail,
      ),
    );
  }

  Future<void> rejectRequest(String requestId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.rejectRequest(requestId));
  }

  Future<void> removeFriend(String friendUserId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.removeFriend(friendUserId));
  }
}

final friendControllerProvider =
    StateNotifierProvider<FriendController, AsyncValue<void>>((ref) {
  return FriendController(ref.watch(friendRepositoryProvider));
});

final friendByUserIdProvider =
    FutureProvider.autoDispose.family<Friend?, String>((ref, userId) async {
  final page = await ref.watch(friendsListProvider.future);
  try {
    return page.content.firstWhere((f) => f.friendUserId == userId);
  } catch (_) {
    return null;
  }
});
