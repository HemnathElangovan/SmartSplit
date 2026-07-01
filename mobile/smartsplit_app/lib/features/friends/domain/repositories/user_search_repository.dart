import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/friends/domain/entities/searchable_user.dart';

abstract class UserSearchRepository {
  Future<PageResponse<SearchableUser>> searchUsers(
    String query, {
    int page = 0,
    int size = 20,
  });
}
