import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartsplit_app/core/config/app_config.dart';
import 'package:smartsplit_app/core/network/api_response.dart';
import 'package:smartsplit_app/core/storage/secure_storage.dart';
import 'package:smartsplit_app/features/auth/domain/entities/auth_tokens.dart';

final secureStorageProvider = Provider<SecureStorageService>(
  (ref) => SecureStorageService(),
);

final dioProvider = Provider<Dio>((ref) {
  final storage = ref.watch(secureStorageProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await storage.getAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401 &&
            error.requestOptions.extra['retried'] != true) {
          final refreshToken = await storage.getRefreshToken();
          if (refreshToken != null && refreshToken.isNotEmpty) {
            try {
              final refreshDio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl));
              final response = await refreshDio.post(
                '/api/v1/auth/refresh',
                data: {'refreshToken': refreshToken},
              );
              final apiResponse = ApiResponse<Map<String, dynamic>>.fromJson(
                response.data as Map<String, dynamic>,
                (json) => json as Map<String, dynamic>,
              );
              final tokens = AuthTokens.fromJson(apiResponse.data!);
              await storage.saveTokens(
                accessToken: tokens.accessToken,
                refreshToken: tokens.refreshToken,
              );

              final opts = error.requestOptions;
              opts.extra['retried'] = true;
              opts.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
              final retryResponse = await dio.fetch(opts);
              return handler.resolve(retryResponse);
            } catch (_) {
              await storage.clearTokens();
            }
          }
        }
        handler.next(error);
      },
    ),
  );

  return dio;
});
