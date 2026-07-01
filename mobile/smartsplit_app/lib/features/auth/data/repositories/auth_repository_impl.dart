import 'package:smartsplit_app/core/storage/secure_storage.dart';
import 'package:smartsplit_app/core/storage/user_cache_service.dart';
import 'package:smartsplit_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:smartsplit_app/features/auth/domain/entities/auth_tokens.dart';
import 'package:smartsplit_app/features/auth/domain/entities/user.dart';
import 'package:smartsplit_app/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required SecureStorageService secureStorage,
    required UserCacheService userCache,
  })  : _remote = remoteDataSource,
        _secureStorage = secureStorage,
        _userCache = userCache;

  final AuthRemoteDataSource _remote;
  final SecureStorageService _secureStorage;
  final UserCacheService _userCache;

  @override
  Future<AuthTokens> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final tokens = await _remote.register(
      email: email,
      password: password,
      displayName: displayName,
    );
    await _persistSession(tokens);
    return tokens;
  }

  @override
  Future<AuthTokens> login({
    required String email,
    required String password,
  }) async {
    final tokens = await _remote.login(email: email, password: password);
    await _persistSession(tokens);
    return tokens;
  }

  @override
  Future<void> logout() async {
    final refreshToken = await _secureStorage.getRefreshToken();
    if (refreshToken != null) {
      try {
        await _remote.logout(refreshToken);
      } catch (_) {}
    }
    await _secureStorage.clearTokens();
    await _userCache.clearUser();
  }

  @override
  Future<void> forgotPassword(String email) =>
      _remote.forgotPassword(email);

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) =>
      _remote.resetPassword(token: token, newPassword: newPassword);

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) =>
      _remote.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

  @override
  Future<User?> getCurrentUser() async {
    final token = await _secureStorage.getAccessToken();
    if (token == null) return null;

    try {
      final user = await _remote.getProfile();
      await _cacheUser(user);
      return user;
    } catch (_) {
      final cached = await _userCache.getCachedUser();
      if (cached != null) return cached;
      return null;
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    final token = await _secureStorage.getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> _persistSession(AuthTokens tokens) async {
    await _secureStorage.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );
    if (tokens.user != null) {
      await _cacheUser(tokens.user!);
    }
  }

  Future<void> _cacheUser(User user) async {
    await _userCache.cacheUser(user);
  }
}
