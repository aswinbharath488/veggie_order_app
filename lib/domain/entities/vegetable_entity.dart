import '../../core/constants/app_enums.dart';

class VegetableEntity {
  final String id;
  final String name;
  final double price;
  final VegetableUnit unit;
  final int stockQuantity;
  final VegetableStatus status;
  final DateTime createdAt;
  final int sortNumber;
  final String? imageUrl;

  const VegetableEntity({
    required this.id,
    required this.name,
    required this.price,
    required this.unit,
    required this.stockQuantity,
    required this.status,
    required this.createdAt,
    this.sortNumber = 0,
    this.imageUrl,
  });
}
