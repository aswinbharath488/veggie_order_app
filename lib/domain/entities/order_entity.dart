import '../../core/constants/app_enums.dart';

class OrderItemEntity {
  final String vegetableId;
  final String vegetableName;
  final double price;
  final VegetableUnit unit;
  final int quantity;

  const OrderItemEntity({
    required this.vegetableId,
    required this.vegetableName,
    required this.price,
    required this.unit,
    required this.quantity,
  });

  double get subtotal => price * quantity;
}

class OrderEntity {
  final String id;
  final String orderId;
  final String shopId;
  final String shopName;
  final List<OrderItemEntity> items;
  final double totalAmount;
  final OrderStatus status;
  final DateTime createdAt;

  const OrderEntity({
    required this.id,
    required this.orderId,
    required this.shopId,
    required this.shopName,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
  });
}
