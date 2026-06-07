import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/constants/app_enums.dart';
import '../../domain/entities/vegetable_entity.dart';
import '../../domain/repositories/vegetable_repository.dart';

class VegetableProvider extends ChangeNotifier {
  final VegetableRepository _repository;

  VegetableProvider(this._repository);

  List<VegetableEntity> _vegetables = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription<List<VegetableEntity>>? _subscription;

  List<VegetableEntity> get vegetables => _vegetables;
  List<VegetableEntity> get availableVegetables => _vegetables
      .where(
        (v) => v.status == VegetableStatus.available && v.stockQuantity > 0,
      )
      .toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  void startListening() {
    _subscription?.cancel();
    _isLoading = true;
    notifyListeners();
    _subscription = _repository.watchVegetables().listen(
      (data) {
        _vegetables = data;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  int get availableCount =>
      _vegetables.where((v) => v.status == VegetableStatus.available).length;

  int get unavailableCount =>
      _vegetables.where((v) => v.status == VegetableStatus.outOfStock).length;

  Future<bool> addVegetable({
    required String name,
    required double price,
    required VegetableUnit unit,
    required int stockQuantity,
    required VegetableStatus status,
    int sortNumber = 0,
  }) async {
    try {
      await _repository.addVegetable(
        name: name,
        price: price,
        unit: unit,
        stockQuantity: stockQuantity,
        status: status,
        sortNumber: sortNumber,
      );
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateVegetable({
    required String id,
    required String name,
    required double price,
    required VegetableUnit unit,
    required int stockQuantity,
    required VegetableStatus status,
    int sortNumber = 0,
  }) async {
    try {
      await _repository.updateVegetable(
        id: id,
        name: name,
        price: price,
        unit: unit,
        stockQuantity: stockQuantity,
        status: status,
        sortNumber: sortNumber,
      );
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleAvailability(VegetableEntity vegetable) async {
    try {
      final newStatus = vegetable.status == VegetableStatus.available
          ? VegetableStatus.outOfStock
          : VegetableStatus.available;
      await _repository.toggleVegetableStatus(vegetable.id, newStatus);
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteVegetable(String id) async {
    try {
      await _repository.deleteVegetable(id);
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
