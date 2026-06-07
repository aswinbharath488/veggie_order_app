import '../../core/constants/app_enums.dart';
import '../../core/utils/email_utils.dart';
import '../../domain/entities/shop_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/shop_repository.dart';
import '../datasources/firestore_datasource.dart';
import '../models/shop_model.dart';

class ShopRepositoryImpl implements ShopRepository {
  final FirestoreDataSource _firestore;
  final AuthRepository _authRepository;

  ShopRepositoryImpl(this._firestore, this._authRepository);

  @override
  Stream<List<ShopEntity>> watchShops() {
    return _firestore.watchShops().map(
      (list) => list.map((m) => m.toEntity()).toList(),
    );
  }

  @override
  Future<List<ShopEntity>> getShops() async {
    final list = await _firestore.getShops();
    return list.map((m) => m.toEntity()).toList();
  }

  @override
  Future<ShopEntity?> getShopById(String id) async {
    final shop = await _firestore.getShopById(id);
    return shop?.toEntity();
  }

  @override
  Future<ShopEntity?> getShopByEmail(String email) async {
    final shop = await _firestore.getShopByEmail(email);
    return shop?.toEntity();
  }

  @override
  Future<ShopEntity?> getShopByAuthUid(String uid) async {
    final shop = await _firestore.getShopByAuthUid(uid);
    return shop?.toEntity();
  }

  @override
  Future<void> addShop({
    required String shopName,
    required String ownerName,
    required String email,
    required String phone,
    required String address,
    required String password,
  }) async {
    final normalizedEmail = EmailUtils.normalize(email);
    final existing = await _firestore.getShopByEmail(normalizedEmail);
    if (existing != null) {
      throw Exception('A shop with this email already exists.');
    }

    final model = ShopModel(
      id: '',
      shopName: shopName.trim(),
      ownerName: ownerName.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      address: address.trim(),
      status: ShopStatus.active,
      createdAt: DateTime.now(),
    );

    final shopId = await _firestore.addShop(model);
    await _authRepository.createShopAuthAccount(
      email: normalizedEmail,
      password: password,
      shopId: shopId,
    );
  }

  @override
  Future<void> updateShop({
    required String id,
    required String shopName,
    required String ownerName,
    required String email,
    required String phone,
    required String address,
  }) async {
    final existing = await _firestore.getShopById(id);
    if (existing == null) throw Exception('Shop not found.');

    final model = ShopModel(
      id: id,
      shopName: shopName.trim(),
      ownerName: ownerName.trim(),
      email: EmailUtils.normalize(email),
      phone: phone.trim(),
      address: address.trim(),
      status: existing.status,
      createdAt: existing.createdAt,
      authUid: existing.authUid,
    );
    return _firestore.updateShop(id, model);
  }

  @override
  Future<void> deleteShop(String id) => _firestore.deleteShop(id);

  @override
  Future<void> updateShopStatus(String id, ShopStatus status) =>
      _firestore.updateShopStatus(id, status);
}
