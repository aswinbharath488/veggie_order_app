import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/constants/app_enums.dart';
import '../../domain/entities/shop_entity.dart';
import '../../domain/repositories/shop_repository.dart';

class ShopProvider extends ChangeNotifier {
  final ShopRepository _repository;

  ShopProvider(this._repository);

  List<ShopEntity> _shops = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription<List<ShopEntity>>? _subscription;

  List<ShopEntity> get shops => _shops;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void startListening() {
    _subscription?.cancel();
    _isLoading = true;
    notifyListeners();
    _subscription = _repository.watchShops().listen(
      (data) {
        _shops = data;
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

  Future<bool> addShop({
    required String shopName,
    required String ownerName,
    required String email,
    required String phone,
    required String address,
    required String password,
  }) async {
    try {
      await _repository.addShop(
        shopName: shopName,
        ownerName: ownerName,
        email: email,
        phone: phone,
        address: address,
        password: password,
      );
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateShop({
    required String id,
    required String shopName,
    required String ownerName,
    required String email,
    required String phone,
    required String address,
  }) async {
    try {
      await _repository.updateShop(
        id: id,
        shopName: shopName,
        ownerName: ownerName,
        email: email,
        phone: phone,
        address: address,
      );
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteShop(String id) async {
    try {
      await _repository.deleteShop(id);
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<ShopEntity?> getShopById(String? id) async {
    if (id == null || id.isEmpty) return null;
    try {
      return await _repository.getShopById(id);
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<bool> toggleShopStatus(ShopEntity shop) async {
    try {
      final newStatus = shop.status == ShopStatus.active
          ? ShopStatus.blocked
          : ShopStatus.active;
      await _repository.updateShopStatus(shop.id, newStatus);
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
