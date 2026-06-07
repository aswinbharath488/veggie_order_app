import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_enums.dart';
import '../../domain/entities/order_entity.dart';

class OrderItemModel extends OrderItemEntity {
  const OrderItemModel({
    required super.vegetableId,
    required super.vegetableName,
    required super.price,
    required super.unit,
    required super.quantity,
  });

  factory OrderItemModel.fromMap(Map<String, dynamic> data) {
    return OrderItemModel(
      vegetableId: data['vegetableId'] ?? '',
      vegetableName: data['vegetableName'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      unit: VegetableUnitExt.fromString(data['unit'] ?? 'kg'),
      quantity: data['quantity'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'vegetableId': vegetableId,
      'vegetableName': vegetableName,
      'price': price,
      'unit': unit.label.toLowerCase(),
      'quantity': quantity,
    };
  }
}

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.orderId,
    required super.shopId,
    required super.shopName,
    required super.items,
    required super.totalAmount,
    required super.status,
    required super.createdAt,
  });

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final itemsList = (data['items'] as List<dynamic>? ?? [])
        .map((e) => OrderItemModel.fromMap(e as Map<String, dynamic>))
        .toList();
    return OrderModel(
      id: doc.id,
      orderId: data['orderId'] ?? '',
      shopId: data['shopId'] ?? '',
      shopName: data['shopName'] ?? '',
      items: itemsList,
      totalAmount: (data['totalAmount'] ?? 0).toDouble(),
      status: OrderStatusExt.fromString(data['status'] ?? 'pending'),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'orderId': orderId,
      'shopId': shopId,
      'shopName': shopName,
      'items': items.map((e) => (e as OrderItemModel).toMap()).toList(),
      'totalAmount': totalAmount,
      'status': status.label.toLowerCase(),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  OrderEntity toEntity() => OrderEntity(
    id: id,
    orderId: orderId,
    shopId: shopId,
    shopName: shopName,
    items: items,
    totalAmount: totalAmount,
    status: status,
    createdAt: createdAt,
  );
}
