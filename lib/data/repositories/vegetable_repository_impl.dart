import '../../core/constants/app_enums.dart';
import '../../domain/entities/vegetable_entity.dart';
import '../../domain/repositories/vegetable_repository.dart';
import '../datasources/firestore_datasource.dart';
import '../models/vegetable_model.dart';

class VegetableRepositoryImpl implements VegetableRepository {
  final FirestoreDataSource _firestore;

  VegetableRepositoryImpl(this._firestore);

  @override
  Stream<List<VegetableEntity>> watchVegetables() {
    return _firestore.watchVegetables().map(
      (list) => list.map((m) => m.toEntity()).toList(),
    );
  }

  @override
  Future<List<VegetableEntity>> getVegetables() async {
    final list = await _firestore.getVegetables();
    return list.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<VegetableEntity>> getAvailableVegetables() async {
    final list = await _firestore.getVegetables();
    return list
        .where(
          (v) => v.status == VegetableStatus.available && v.stockQuantity > 0,
        )
        .map((m) => m.toEntity())
        .toList();
  }

  @override
  Future<void> addVegetable({
    required String name,
    required double price,
    required VegetableUnit unit,
    required int stockQuantity,
    required VegetableStatus status,
    int sortNumber = 0,
  }) {
    final model = VegetableModel(
      id: '',
      name: name.trim(),
      price: price,
      unit: unit,
      stockQuantity: stockQuantity,
      status: status,
      createdAt: DateTime.now(),
      sortNumber: sortNumber,
    );
    return _firestore.addVegetable(model);
  }

  @override
  Future<void> updateVegetable({
    required String id,
    required String name,
    required double price,
    required VegetableUnit unit,
    required int stockQuantity,
    required VegetableStatus status,
    int sortNumber = 0,
  }) async {
    final existing = await _firestore.getVegetableById(id);
    final model = VegetableModel(
      id: id,
      name: name.trim(),
      price: price,
      unit: unit,
      stockQuantity: stockQuantity,
      status: status,
      createdAt: existing?.createdAt ?? DateTime.now(),
      sortNumber: sortNumber,
      imageUrl: existing?.imageUrl,
    );
    return _firestore.updateVegetable(id, model);
  }

  @override
  Future<void> toggleVegetableStatus(String id, VegetableStatus status) async {
    final existing = await _firestore.getVegetableById(id);
    if (existing == null) return;
    final model = VegetableModel(
      id: id,
      name: existing.name,
      price: existing.price,
      unit: existing.unit,
      stockQuantity: existing.stockQuantity,
      status: status,
      createdAt: existing.createdAt,
      sortNumber: existing.sortNumber,
      imageUrl: existing.imageUrl,
    );
    return _firestore.updateVegetable(id, model);
  }

  @override
  Future<void> deleteVegetable(String id) => _firestore.deleteVegetable(id);
}
