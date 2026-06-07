import '../entities/vegetable_entity.dart';
import '../../core/constants/app_enums.dart';

abstract class VegetableRepository {
  Stream<List<VegetableEntity>> watchVegetables();

  Future<List<VegetableEntity>> getVegetables();

  Future<List<VegetableEntity>> getAvailableVegetables();

  Future<void> addVegetable({
    required String name,
    required double price,
    required VegetableUnit unit,
    required int stockQuantity,
    required VegetableStatus status,
    int sortNumber = 0,
  });

  Future<void> updateVegetable({
    required String id,
    required String name,
    required double price,
    required VegetableUnit unit,
    required int stockQuantity,
    required VegetableStatus status,
    int sortNumber = 0,
  });

  Future<void> toggleVegetableStatus(String id, VegetableStatus status);

  Future<void> deleteVegetable(String id);
}
