import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_enums.dart';
import '../../core/utils/email_utils.dart';
import '../../domain/entities/shop_entity.dart';

class ShopModel extends ShopEntity {
  const ShopModel({
    required super.id,
    required super.shopName,
    required super.ownerName,
    required super.email,
    required super.phone,
    required super.address,
    required super.status,
    required super.createdAt,
    super.authUid,
  });

  factory ShopModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ShopModel(
      id: doc.id,
      shopName: data['shopName'] ?? '',
      ownerName: data['ownerName'] ?? '',
      email: EmailUtils.normalize(data['email'] ?? ''),
      phone: data['phone'] ?? '',
      address: data['address'] ?? '',
      status: ShopStatusExt.fromString(data['status'] ?? 'active'),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      authUid: data['authUid'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'shopName': shopName,
      'ownerName': ownerName,
      'email': EmailUtils.normalize(email),
      'phone': phone,
      'address': address,
      'status': status.label.toLowerCase(),
      'createdAt': Timestamp.fromDate(createdAt),
      if (authUid != null) 'authUid': authUid,
    };
  }

  ShopEntity toEntity() => ShopEntity(
    id: id,
    shopName: shopName,
    ownerName: ownerName,
    email: email,
    phone: phone,
    address: address,
    status: status,
    createdAt: createdAt,
    authUid: authUid,
  );

  ShopModel copyWithAuthUid(String uid) {
    return ShopModel(
      id: id,
      shopName: shopName,
      ownerName: ownerName,
      email: email,
      phone: phone,
      address: address,
      status: status,
      createdAt: createdAt,
      authUid: uid,
    );
  }
}
