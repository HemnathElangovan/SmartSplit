import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartsplit_app/core/network/dio_client.dart';
import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/groups/data/datasources/group_remote_datasource.dart';
import 'package:smartsplit_app/features/groups/data/repositories/group_repository_impl.dart';
import 'package:smartsplit_app/features/groups/domain/entities/group.dart';
import 'package:smartsplit_app/features/groups/domain/repositories/group_repository.dart';

final groupRepositoryProvider = Provider<GroupRepository>((ref) {
  return GroupRepositoryImpl(GroupRemoteDataSource(ref.watch(dioProvider)));
});

final groupsListProvider =
    FutureProvider.autoDispose<PageResponse<ExpenseGroup>>((ref) async {
  final repo = ref.watch(groupRepositoryProvider);
  return repo.listGroups();
});

final groupDetailProvider =
    FutureProvider.autoDispose.family<GroupDetail, String>((ref, id) async {
  final repo = ref.watch(groupRepositoryProvider);
  return repo.getGroup(id);
});

final groupMembersProvider =
    FutureProvider.autoDispose.family<List<GroupMember>, String>((ref, groupId) async {
  final repo = ref.watch(groupRepositoryProvider);
  return repo.listMembers(groupId);
});

final pendingGroupInvitationsProvider =
    FutureProvider.autoDispose<List<GroupInvitation>>((ref) async {
  final repo = ref.watch(groupRepositoryProvider);
  return repo.pendingInvitations();
});

class GroupController extends StateNotifier<AsyncValue<void>> {
  GroupController(this._repository) : super(const AsyncData(null));

  final GroupRepository _repository;

  Future<ExpenseGroup?> createGroup({
    required String name,
    String? description,
    String defaultCurrency = 'USD',
    bool simplifyDebts = false,
    bool allowMemberInvites = true,
    required String myDisplayName,
    String? myEmail,
  }) async {
    state = const AsyncLoading();
    ExpenseGroup? result;
    state = await AsyncValue.guard(() async {
      result = await _repository.createGroup(
        name: name,
        description: description,
        defaultCurrency: defaultCurrency,
        simplifyDebts: simplifyDebts,
        allowMemberInvites: allowMemberInvites,
        myDisplayName: myDisplayName,
        myEmail: myEmail,
      );
    });
    return state.hasError ? null : result;
  }

  Future<void> inviteMember(
    String groupId, {
    required String userId,
    required String displayName,
    String? email,
    String? message,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.inviteMember(
        groupId,
        userId: userId,
        displayName: displayName,
        email: email,
        message: message,
      ),
    );
  }

  Future<void> acceptInvitation(String invitationId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.acceptInvitation(invitationId),
    );
  }

  Future<void> rejectInvitation(String invitationId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.rejectInvitation(invitationId),
    );
  }

  Future<void> leaveGroup(String groupId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.leaveGroup(groupId));
  }

  Future<void> removeMember(String groupId, String userId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.removeMember(groupId, userId),
    );
  }

  Future<void> deleteGroup(String groupId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.deleteGroup(groupId));
  }
}

final groupControllerProvider =
    StateNotifierProvider<GroupController, AsyncValue<void>>((ref) {
  return GroupController(ref.watch(groupRepositoryProvider));
});
