import 'package:smartsplit_app/features/auth/domain/entities/auth_tokens.dart';
import 'package:smartsplit_app/features/auth/domain/entities/user.dart';

abstract class AuthRepository {
  Future<AuthTokens> register({
    required String email,
    required String password,
    required String displayName,
  });

  Future<AuthTokens> login({
    required String email,
    required String password,
  });

  Future<void> logout();

  Future<void> forgotPassword(String email);

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  });

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<User?> getCurrentUser();

  Future<bool> isAuthenticated();
}
