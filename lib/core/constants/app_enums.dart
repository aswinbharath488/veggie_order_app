enum UserRole { store, shop }

enum VegetableUnit { kg, box, bag, packet }

enum VegetableStatus { available, outOfStock }

enum ShopStatus { active, blocked }

enum OrderStatus { pending, approved, rejected, cancelled }

extension VegetableUnitExt on VegetableUnit {
  String get label {
    switch (this) {
      case VegetableUnit.kg:
        return 'Kg';
      case VegetableUnit.box:
        return 'Box';
      case VegetableUnit.bag:
        return 'Bag';
      case VegetableUnit.packet:
        return 'Packet';
    }
  }

  static VegetableUnit fromString(String value) {
    switch (value.toLowerCase()) {
      case 'box':
        return VegetableUnit.box;
      case 'bag':
        return VegetableUnit.bag;
      case 'packet':
      case 'piece':
        return VegetableUnit.packet;
      default:
        return VegetableUnit.kg;
    }
  }
}

extension VegetableStatusExt on VegetableStatus {
  String get label =>
      this == VegetableStatus.available ? 'Available' : 'Out of Stock';

  static VegetableStatus fromString(String value) {
    return value.toLowerCase().replaceAll(' ', '') == 'outofstock'
        ? VegetableStatus.outOfStock
        : VegetableStatus.available;
  }
}

extension ShopStatusExt on ShopStatus {
  String get label => this == ShopStatus.active ? 'Active' : 'Blocked';

  static ShopStatus fromString(String value) {
    return value.toLowerCase() == 'blocked'
        ? ShopStatus.blocked
        : ShopStatus.active;
  }
}

extension OrderStatusExt on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.approved:
        return 'Approved';
      case OrderStatus.rejected:
        return 'Rejected';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  static OrderStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'approved':
        return OrderStatus.approved;
      case 'rejected':
        return OrderStatus.rejected;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.pending;
    }
  }
}

extension UserRoleExt on UserRole {
  String get label => this == UserRole.store ? 'store' : 'shop';

  static UserRole fromString(String value) {
    return value.toLowerCase() == 'shop' ? UserRole.shop : UserRole.store;
  }
}
