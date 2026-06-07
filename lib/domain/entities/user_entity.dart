import '../../core/constants/app_enums.dart';

class UserEntity {
  final String uid;
  final String email;
  final UserRole role;
  final String? shopId;
  final String? shopName;

  const UserEntity({
    required this.uid,
    required this.email,
    required this.role,
    this.shopId,
    this.shopName,
  });
}
