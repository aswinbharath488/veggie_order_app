import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_enums.dart';
import '../../core/utils/email_utils.dart';
import '../models/order_model.dart';
import '../models/shop_model.dart';
import '../models/vegetable_model.dart';

class FirestoreDataSource {
  final FirebaseFirestore _firestore;

  FirestoreDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  // Vegetables
  Stream<List<VegetableModel>> watchVegetables() {
    return _firestore
        .collection(AppConstants.vegetablesCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map(VegetableModel.fromFirestore).toList(),
        );
  }

  Future<List<VegetableModel>> getVegetables() async {
    final snapshot = await _firestore
        .collection(AppConstants.vegetablesCollection)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map(VegetableModel.fromFirestore).toList();
  }

  Future<void> addVegetable(VegetableModel vegetable) {
    return _firestore
        .collection(AppConstants.vegetablesCollection)
        .add(vegetable.toFirestore());
  }

  Future<void> updateVegetable(String id, VegetableModel vegetable) {
    return _firestore
        .collection(AppConstants.vegetablesCollection)
        .doc(id)
        .update(vegetable.toFirestore());
  }

  Future<void> deleteVegetable(String id) {
    return _firestore
        .collection(AppConstants.vegetablesCollection)
        .doc(id)
        .delete();
  }

  Future<VegetableModel?> getVegetableById(String id) async {
    final doc = await _firestore
        .collection(AppConstants.vegetablesCollection)
        .doc(id)
        .get();
    if (!doc.exists) return null;
    return VegetableModel.fromFirestore(doc);
  }

  // Shops
  Stream<List<ShopModel>> watchShops() {
    return _firestore
        .collection(AppConstants.shopsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(ShopModel.fromFirestore).toList());
  }

  Future<List<ShopModel>> getShops() async {
    final snapshot = await _firestore
        .collection(AppConstants.shopsCollection)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map(ShopModel.fromFirestore).toList();
  }

  Future<ShopModel?> getShopById(String id) async {
    final doc = await _firestore
        .collection(AppConstants.shopsCollection)
        .doc(id)
        .get();
    if (!doc.exists) return null;
    return ShopModel.fromFirestore(doc);
  }

  Future<ShopModel?> getShopByEmail(String email) async {
    final normalized = EmailUtils.normalize(email);
    final snapshot = await _firestore
        .collection(AppConstants.shopsCollection)
        .where('email', isEqualTo: normalized)
        .limit(1)
        .get();
    if (snapshot.docs.isNotEmpty) {
      return ShopModel.fromFirestore(snapshot.docs.first);
    }

    // Fallback for shops added manually with non-normalized email casing.
    final allShops = await _firestore
        .collection(AppConstants.shopsCollection)
        .get();
    for (final doc in allShops.docs) {
      final storedEmail = doc.data()['email'] as String?;
      if (storedEmail != null &&
          EmailUtils.normalize(storedEmail) == normalized) {
        return ShopModel.fromFirestore(doc);
      }
    }
    return null;
  }

  Future<ShopModel?> getShopByAuthUid(String uid) async {
    final snapshot = await _firestore
        .collection(AppConstants.shopsCollection)
        .where('authUid', isEqualTo: uid)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return ShopModel.fromFirestore(snapshot.docs.first);
  }

  Future<String> addShop(ShopModel shop) async {
    final doc = await _firestore
        .collection(AppConstants.shopsCollection)
        .add(shop.toFirestore());
    return doc.id;
  }

  Future<void> updateShop(String id, ShopModel shop) {
    return _firestore
        .collection(AppConstants.shopsCollection)
        .doc(id)
        .update(shop.toFirestore());
  }

  Future<void> deleteShop(String id) {
    return _firestore.collection(AppConstants.shopsCollection).doc(id).delete();
  }

  Future<void> updateShopStatus(String id, ShopStatus status) {
    return _firestore.collection(AppConstants.shopsCollection).doc(id).update({
      'status': status.label.toLowerCase(),
    });
  }

  // Orders
  Stream<List<OrderModel>> watchAllOrders() {
    return _firestore
        .collection(AppConstants.ordersCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(OrderModel.fromFirestore).toList(),
        );
  }

  Stream<List<OrderModel>> watchShopOrders(String shopId) {
    return _firestore
        .collection(AppConstants.ordersCollection)
        .where('shopId', isEqualTo: shopId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(OrderModel.fromFirestore).toList(),
        );
  }

  Future<void> addOrder(OrderModel order) {
    return _firestore
        .collection(AppConstants.ordersCollection)
        .add(order.toFirestore());
  }

  Future<void> updateOrderStatus(String id, OrderStatus status) {
    return _firestore.collection(AppConstants.ordersCollection).doc(id).update({
      'status': status.label.toLowerCase(),
    });
  }

  Future<OrderModel?> getOrderById(String id) async {
    final doc = await _firestore
        .collection(AppConstants.ordersCollection)
        .doc(id)
        .get();
    if (!doc.exists) return null;
    return OrderModel.fromFirestore(doc);
  }
}
