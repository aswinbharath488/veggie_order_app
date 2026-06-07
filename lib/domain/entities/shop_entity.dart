import '../../core/constants/app_enums.dart';

class ShopEntity {
  final String id;
  final String shopName;
  final String ownerName;
  final String email;
  final String phone;
  final String address;
  final ShopStatus status;
  final DateTime createdAt;
  final String? authUid;

  const ShopEntity({
    required this.id,
    required this.shopName,
    required this.ownerName,
    required this.email,
    required this.phone,
    required this.address,
    required this.status,
    required this.createdAt,
    this.authUid,
  });
}
