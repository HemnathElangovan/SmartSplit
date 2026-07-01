import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/friends/data/datasources/user_search_remote_datasource.dart';
import 'package:smartsplit_app/features/friends/domain/entities/searchable_user.dart';
import 'package:smartsplit_app/features/friends/domain/repositories/user_search_repository.dart';

class UserSearchRepositoryImpl implements UserSearchRepository {
  UserSearchRepositoryImpl(this._remote);

  final UserSearchRemoteDataSource _remote;

  @override
  Future<PageResponse<SearchableUser>> searchUsers(
    String query, {
    int page = 0,
    int size = 20,
  }) =>
      _remote.searchUsers(query, page: page, size: size);
}
