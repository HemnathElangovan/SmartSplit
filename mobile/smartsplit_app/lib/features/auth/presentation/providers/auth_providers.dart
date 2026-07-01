import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartsplit_app/core/network/dio_client.dart';
import 'package:smartsplit_app/core/storage/user_cache_service.dart';
import 'package:smartsplit_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:smartsplit_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:smartsplit_app/features/auth/domain/entities/user.dart';
import 'package:smartsplit_app/features/auth/domain/repositories/auth_repository.dart';

final userCacheProvider = Provider<UserCacheService>((ref) => UserCacheService());

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: AuthRemoteDataSource(ref.watch(dioProvider)),
    secureStorage: ref.watch(secureStorageProvider),
    userCache: ref.watch(userCacheProvider),
  );
});

final authStateProvider = FutureProvider<User?>((ref) async {
  final repository = ref.watch(authRepositoryProvider);
  final isAuth = await repository.isAuthenticated();
  if (!isAuth) return null;
  return repository.getCurrentUser();
});

class AuthController extends StateNotifier<AsyncValue<void>> {
  AuthController(this._repository) : super(const AsyncData(null));

  final AuthRepository _repository;

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.login(email: email, password: password),
    );
  }

  Future<void> register(String email, String password, String displayName) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.register(
        email: email,
        password: password,
        displayName: displayName,
      ),
    );
  }

  Future<void> logout() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.logout());
  }

  Future<void> forgotPassword(String email) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.forgotPassword(email));
  }

  Future<void> resetPassword(String token, String newPassword) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.resetPassword(token: token, newPassword: newPassword),
    );
  }

  Future<void> changePassword(String current, String newPassword) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repository.changePassword(
        currentPassword: current,
        newPassword: newPassword,
      ),
    );
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<void>>((ref) {
  return AuthController(ref.watch(authRepositoryProvider));
});
