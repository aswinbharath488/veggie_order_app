import '../entities/shop_entity.dart';
import '../../core/constants/app_enums.dart';

abstract class ShopRepository {
  Stream<List<ShopEntity>> watchShops();

  Future<List<ShopEntity>> getShops();

  Future<ShopEntity?> getShopById(String id);

  Future<ShopEntity?> getShopByEmail(String email);

  Future<ShopEntity?> getShopByAuthUid(String uid);

  Future<void> addShop({
    required String shopName,
    required String ownerName,
    required String email,
    required String phone,
    required String address,
    required String password,
  });

  Future<void> updateShop({
    required String id,
    required String shopName,
    required String ownerName,
    required String email,
    required String phone,
    required String address,
  });

  Future<void> deleteShop(String id);

  Future<void> updateShopStatus(String id, ShopStatus status);
}
