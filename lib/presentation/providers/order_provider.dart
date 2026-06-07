import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/constants/app_enums.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/entities/vegetable_entity.dart';
import '../../domain/repositories/order_repository.dart';

class CartItem {
  final VegetableEntity vegetable;
  int quantity;
  VegetableUnit selectedUnit;

  CartItem({
    required this.vegetable,
    this.quantity = 1,
    VegetableUnit? selectedUnit,
  }) : selectedUnit = selectedUnit ?? vegetable.unit;

  double get subtotal => vegetable.price * quantity;
}

class OrderProvider extends ChangeNotifier {
  final OrderRepository _repository;

  OrderProvider(this._repository);

  List<OrderEntity> _orders = [];
  final List<CartItem> _cartItems = [];
  bool _isLoading = false;
  bool _isPlacingOrder = false;
  String? _error;
  StreamSubscription<List<OrderEntity>>? _subscription;

  List<OrderEntity> get orders => _orders;
  List<CartItem> get cartItems => List.unmodifiable(_cartItems);
  bool get isLoading => _isLoading;
  bool get isPlacingOrder => _isPlacingOrder;
  String? get error => _error;

  int get cartItemCount =>
      _cartItems.fold(0, (sum, item) => sum + item.quantity);

  double get cartTotal =>
      _cartItems.fold(0.0, (sum, item) => sum + item.subtotal);

  void startListeningAll() {
    _subscription?.cancel();
    _isLoading = true;
    notifyListeners();
    _subscription = _repository.watchAllOrders().listen(
      (data) {
        _orders = data;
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

  void startListeningShop(String shopId) {
    _subscription?.cancel();
    _isLoading = true;
    notifyListeners();
    _subscription = _repository
        .watchShopOrders(shopId)
        .listen(
          (data) {
            _orders = data;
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

  CartItem? getCartItem(String vegetableId) =>
      _cartItems.where((item) => item.vegetable.id == vegetableId).firstOrNull;

  void addToCart(VegetableEntity vegetable, {VegetableUnit? unit}) {
    if (vegetable.status != VegetableStatus.available ||
        vegetable.stockQuantity <= 0) {
      _error = '${vegetable.name} is not available.';
      notifyListeners();
      return;
    }

    final existing = getCartItem(vegetable.id);

    if (existing != null) {
      if (existing.quantity >= vegetable.stockQuantity) {
        _error = 'Cannot add more than available stock.';
        notifyListeners();
        return;
      }
      existing.quantity++;
    } else {
      _cartItems.add(
        CartItem(vegetable: vegetable, selectedUnit: unit ?? vegetable.unit),
      );
    }
    _error = null;
    notifyListeners();
  }

  void updateCartItemUnit(CartItem item, VegetableUnit unit) {
    item.selectedUnit = unit;
    notifyListeners();
  }

  void repeatLastOrder() {
    final lastPending = _orders
        .where((o) => o.status == OrderStatus.pending)
        .firstOrNull;
    final last = lastPending ?? _orders.firstOrNull;
    if (last == null) {
      _error = 'No previous order to repeat.';
      notifyListeners();
      return;
    }
    clearCart();
    for (final orderItem in last.items) {
      final veg = VegetableEntity(
        id: orderItem.vegetableId,
        name: orderItem.vegetableName,
        price: orderItem.price,
        unit: orderItem.unit,
        stockQuantity: 999,
        status: VegetableStatus.available,
        createdAt: DateTime.now(),
      );
      _cartItems.add(
        CartItem(
          vegetable: veg,
          quantity: orderItem.quantity,
          selectedUnit: orderItem.unit,
        ),
      );
    }
    _error = null;
    notifyListeners();
  }

  int get pendingOrderCount =>
      _orders.where((o) => o.status == OrderStatus.pending).length;

  int get totalOrderCount => _orders.length;

  void increaseQuantity(CartItem item) {
    if (item.quantity >= item.vegetable.stockQuantity) {
      _error =
          'Cannot exceed available stock (${item.vegetable.stockQuantity}).';
      notifyListeners();
      return;
    }
    item.quantity++;
    _error = null;
    notifyListeners();
  }

  void decreaseQuantity(CartItem item) {
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _cartItems.remove(item);
    }
    notifyListeners();
  }

  void removeFromCart(CartItem item) {
    _cartItems.remove(item);
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  Future<bool> placeOrder({
    required String shopId,
    required String shopName,
  }) async {
    if (_isPlacingOrder) return false;
    if (_cartItems.isEmpty) {
      _error = 'Cart is empty.';
      notifyListeners();
      return false;
    }

    _isPlacingOrder = true;
    _error = null;
    notifyListeners();

    try {
      final items = _cartItems
          .map(
            (c) => OrderItemEntity(
              vegetableId: c.vegetable.id,
              vegetableName: c.vegetable.name,
              price: c.vegetable.price,
              unit: c.selectedUnit,
              quantity: c.quantity,
            ),
          )
          .toList();

      await _repository.placeOrder(
        shopId: shopId,
        shopName: shopName,
        items: items,
        totalAmount: cartTotal,
      );
      clearCart();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isPlacingOrder = false;
      notifyListeners();
    }
  }

  Future<bool> updateOrderStatus(String orderDocId, OrderStatus status) async {
    try {
      await _repository.updateOrderStatus(orderDocId, status);
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelOrder(String orderDocId) async {
    try {
      await _repository.cancelOrderByShop(orderDocId);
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

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    final iterator = this.iterator;
    if (iterator.moveNext()) return iterator.current;
    return null;
  }
}
