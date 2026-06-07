import '../entities/user_entity.dart';
import '../../core/constants/app_enums.dart';

abstract class AuthRepository {
  Future<UserEntity?> login({
    required String email,
    required String password,
    required UserRole role,
  });

  Future<void> logout();

  Future<UserEntity?> getCurrentUser();

  Future<UserEntity?> validateSession();

  Future<bool> isLoggedIn();

  Future<UserRole?> getSavedRole();

  Future<void> createShopAuthAccount({
    required String email,
    required String password,
    required String shopId,
  });
}
