import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_enums.dart';
import '../../domain/entities/vegetable_entity.dart';

class VegetableModel extends VegetableEntity {
  const VegetableModel({
    required super.id,
    required super.name,
    required super.price,
    required super.unit,
    required super.stockQuantity,
    required super.status,
    required super.createdAt,
    super.sortNumber,
    super.imageUrl,
  });

  factory VegetableModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return VegetableModel(
      id: doc.id,
      name: data['name'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      unit: VegetableUnitExt.fromString(data['unit'] ?? 'kg'),
      stockQuantity: data['stockQuantity'] ?? 0,
      status: VegetableStatusExt.fromString(data['status'] ?? 'available'),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      sortNumber: data['sortNumber'] ?? 0,
      imageUrl: data['imageUrl'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'price': price,
      'unit': unit.label.toLowerCase(),
      'stockQuantity': stockQuantity,
      'status': status == VegetableStatus.available
          ? 'available'
          : 'out of stock',
      'createdAt': Timestamp.fromDate(createdAt),
      'sortNumber': sortNumber,
      if (imageUrl != null) 'imageUrl': imageUrl,
    };
  }

  VegetableEntity toEntity() => VegetableEntity(
    id: id,
    name: name,
    price: price,
    unit: unit,
    stockQuantity: stockQuantity,
    status: status,
    createdAt: createdAt,
    sortNumber: sortNumber,
    imageUrl: imageUrl,
  );
}
