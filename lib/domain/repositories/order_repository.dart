import '../entities/order_entity.dart';
import '../../core/constants/app_enums.dart';

abstract class OrderRepository {
  Stream<List<OrderEntity>> watchAllOrders();

  Stream<List<OrderEntity>> watchShopOrders(String shopId);

  Future<void> placeOrder({
    required String shopId,
    required String shopName,
    required List<OrderItemEntity> items,
    required double totalAmount,
  });

  Future<void> updateOrderStatus(String orderDocId, OrderStatus status);

  Future<void> cancelOrderByShop(String orderDocId);

  Future<void> updateStockAfterOrder(List<OrderItemEntity> items);
}
