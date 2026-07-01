import 'package:dio/dio.dart';
import 'package:smartsplit_app/core/network/api_helpers.dart';
import 'package:smartsplit_app/core/network/page_response.dart';
import 'package:smartsplit_app/features/friends/domain/entities/searchable_user.dart';

class UserSearchRemoteDataSource {
  UserSearchRemoteDataSource(this._dio);

  final Dio _dio;

  Future<PageResponse<SearchableUser>> searchUsers(
    String query, {
    int page = 0,
    int size = 20,
  }) async {
    final response = await _dio.get(
      '/api/v1/users/search',
      queryParameters: {'q': query, 'page': page, 'size': size},
    );
    return parsePageData(response.data, SearchableUser.fromJson);
  }
}
