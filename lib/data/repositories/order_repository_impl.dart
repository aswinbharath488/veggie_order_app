import 'package:uuid/uuid.dart';
import '../../core/constants/app_enums.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/firestore_datasource.dart';
import '../models/order_model.dart';
import '../models/vegetable_model.dart';

class OrderRepositoryImpl implements OrderRepository {
  final FirestoreDataSource _firestore;
  final _uuid = const Uuid();

  OrderRepositoryImpl(this._firestore);

  @override
  Stream<List<OrderEntity>> watchAllOrders() {
    return _firestore.watchAllOrders().map(
      (list) => list.map((m) => m.toEntity()).toList(),
    );
  }

  @override
  Stream<List<OrderEntity>> watchShopOrders(String shopId) {
    return _firestore
        .watchShopOrders(shopId)
        .map((list) => list.map((m) => m.toEntity()).toList());
  }

  @override
  Future<void> placeOrder({
    required String shopId,
    required String shopName,
    required List<OrderItemEntity> items,
    required double totalAmount,
  }) async {
    for (final item in items) {
      final vegetable = await _firestore.getVegetableById(item.vegetableId);
      if (vegetable == null) {
        throw Exception('${item.vegetableName} is no longer available.');
      }
      if (vegetable.status != VegetableStatus.available) {
        throw Exception('${item.vegetableName} is out of stock.');
      }
      if (item.quantity > vegetable.stockQuantity) {
        throw Exception(
          'Only ${vegetable.stockQuantity} ${vegetable.unit.label} of ${item.vegetableName} available.',
        );
      }
    }

    final orderId = 'ORD-${_uuid.v4().substring(0, 8).toUpperCase()}';
    final order = OrderModel(
      id: '',
      orderId: orderId,
      shopId: shopId,
      shopName: shopName,
      items: items
          .map(
            (e) => OrderItemModel(
              vegetableId: e.vegetableId,
              vegetableName: e.vegetableName,
              price: e.price,
              unit: e.unit,
              quantity: e.quantity,
            ),
          )
          .toList(),
      totalAmount: totalAmount,
      status: OrderStatus.pending,
      createdAt: DateTime.now(),
    );

    await _firestore.addOrder(order);
    await updateStockAfterOrder(items);
  }

  @override
  Future<void> updateOrderStatus(String orderDocId, OrderStatus status) {
    return _firestore.updateOrderStatus(orderDocId, status);
  }

  @override
  Future<void> cancelOrderByShop(String orderDocId) async {
    final order = await _firestore.getOrderById(orderDocId);
    if (order == null) throw Exception('Order not found.');
    if (order.status != OrderStatus.pending) {
      throw Exception('Only pending orders can be cancelled.');
    }
    await _firestore.updateOrderStatus(orderDocId, OrderStatus.cancelled);

    for (final item in order.items) {
      final vegetable = await _firestore.getVegetableById(item.vegetableId);
      if (vegetable != null) {
        final updated = VegetableModel(
          id: vegetable.id,
          name: vegetable.name,
          price: vegetable.price,
          unit: vegetable.unit,
          stockQuantity: vegetable.stockQuantity + item.quantity,
          status: VegetableStatus.available,
          createdAt: vegetable.createdAt,
        );
        await _firestore.updateVegetable(vegetable.id, updated);
      }
    }
  }

  @override
  Future<void> updateStockAfterOrder(List<OrderItemEntity> items) async {
    for (final item in items) {
      final vegetable = await _firestore.getVegetableById(item.vegetableId);
      if (vegetable == null) continue;

      final newStock = vegetable.stockQuantity - item.quantity;
      final updated = VegetableModel(
        id: vegetable.id,
        name: vegetable.name,
        price: vegetable.price,
        unit: vegetable.unit,
        stockQuantity: newStock < 0 ? 0 : newStock,
        status: newStock <= 0 ? VegetableStatus.outOfStock : vegetable.status,
        createdAt: vegetable.createdAt,
      );
      await _firestore.updateVegetable(vegetable.id, updated);
    }
  }
}
