import 'package:dio/dio.dart';
import 'package:smartsplit_app/core/network/api_response.dart';
import 'package:smartsplit_app/features/auth/domain/entities/auth_tokens.dart';
import 'package:smartsplit_app/features/auth/domain/entities/user.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._dio);

  final Dio _dio;

  Future<AuthTokens> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final response = await _dio.post(
      '/api/v1/auth/register',
      data: {
        'email': email,
        'password': password,
        'displayName': displayName,
      },
    );
    return _parseAuthResponse(response.data);
  }

  Future<AuthTokens> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post(
      '/api/v1/auth/login',
      data: {'email': email, 'password': password},
    );
    return _parseAuthResponse(response.data);
  }

  Future<void> logout(String refreshToken) async {
    await _dio.post(
      '/api/v1/auth/logout',
      data: {'refreshToken': refreshToken},
    );
  }

  Future<void> forgotPassword(String email) async {
    await _dio.post(
      '/api/v1/auth/forgot-password',
      data: {'email': email},
    );
  }

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    await _dio.post(
      '/api/v1/auth/reset-password',
      data: {'token': token, 'newPassword': newPassword},
    );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _dio.post(
      '/api/v1/auth/change-password',
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }

  Future<User> getProfile() async {
    final response = await _dio.get('/api/v1/auth/me');
    final apiResponse = ApiResponse<Map<String, dynamic>>.fromJson(
      response.data as Map<String, dynamic>,
      (json) => json as Map<String, dynamic>,
    );
    return User.fromJson(apiResponse.data!);
  }

  AuthTokens _parseAuthResponse(dynamic data) {
    final apiResponse = ApiResponse<Map<String, dynamic>>.fromJson(
      data as Map<String, dynamic>,
      (json) => json as Map<String, dynamic>,
    );
    if (!apiResponse.success || apiResponse.data == null) {
      throw DioException(
        requestOptions: RequestOptions(),
        message: apiResponse.message,
      );
    }
    return AuthTokens.fromJson(apiResponse.data!);
  }
}
