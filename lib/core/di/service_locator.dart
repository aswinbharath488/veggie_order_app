import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/datasources/firebase_auth_datasource.dart';
import '../../data/datasources/firestore_datasource.dart';
import '../../data/datasources/local_storage_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/order_repository_impl.dart';
import '../../data/repositories/shop_repository_impl.dart';
import '../../data/repositories/vegetable_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/order_repository.dart';
import '../../domain/repositories/shop_repository.dart';
import '../../domain/repositories/vegetable_repository.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/providers/order_provider.dart';
import '../../presentation/providers/shop_provider.dart';
import '../../presentation/providers/vegetable_provider.dart';

class ServiceLocator {
  static late SharedPreferences _prefs;
  static late AuthRepository authRepository;
  static late VegetableRepository vegetableRepository;
  static late ShopRepository shopRepository;
  static late OrderRepository orderRepository;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    final localStorage = LocalStorageDataSource(_prefs);
    final authDataSource = FirebaseAuthDataSource(
      auth: FirebaseAuth.instance,
      firestore: FirebaseFirestore.instance,
    );
    final firestoreDataSource = FirestoreDataSource(
      firestore: FirebaseFirestore.instance,
    );

    authRepository = AuthRepositoryImpl(
      authDataSource: authDataSource,
      firestoreDataSource: firestoreDataSource,
      localStorage: localStorage,
    );

    vegetableRepository = VegetableRepositoryImpl(firestoreDataSource);

    shopRepository = ShopRepositoryImpl(firestoreDataSource, authRepository);

    orderRepository = OrderRepositoryImpl(firestoreDataSource);
  }

  static AppAuthProvider createAuthProvider() =>
      AppAuthProvider(authRepository);

  static VegetableProvider createVegetableProvider() =>
      VegetableProvider(vegetableRepository);

  static ShopProvider createShopProvider() => ShopProvider(shopRepository);

  static OrderProvider createOrderProvider() => OrderProvider(orderRepository);
}
