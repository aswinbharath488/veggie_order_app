import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../../core/constants/app_enums.dart';
import '../../core/utils/email_utils.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_auth_datasource.dart';
import '../datasources/firestore_datasource.dart';
import '../datasources/local_storage_datasource.dart';
import '../models/shop_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDataSource _authDataSource;
  final FirestoreDataSource _firestoreDataSource;
  final LocalStorageDataSource _localStorage;

  AuthRepositoryImpl({
    required FirebaseAuthDataSource authDataSource,
    required FirestoreDataSource firestoreDataSource,
    required LocalStorageDataSource localStorage,
  }) : _authDataSource = authDataSource,
       _firestoreDataSource = firestoreDataSource,
       _localStorage = localStorage;

  @override
  Future<UserEntity?> login({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    final normalizedEmail = EmailUtils.normalize(email);

    try {
      final credential = await _authDataSource.signInWithEmailPassword(
        email: normalizedEmail,
        password: password,
      );
      final uid = credential.user!.uid;
      final userData = await _authDataSource.getUserData(uid);

      if (role == UserRole.shop) {
        return _completeShopLogin(
          uid: uid,
          email: normalizedEmail,
          userData: userData,
        );
      }

      return _completeStoreLogin(
        uid: uid,
        email: normalizedEmail,
        userData: userData,
      );
    } on FirebaseAuthException catch (e) {
      if (kDebugMode) {
        debugPrint(
          'Shop/Store login FirebaseAuth error: ${e.code} ${e.message}',
        );
      }
      throw Exception(_mapAuthError(e));
    } on FirebaseException catch (e) {
      await _authDataSource.signOut();
      if (kDebugMode) {
        debugPrint('Shop/Store login Firestore error: ${e.code} ${e.message}');
      }
      throw Exception(_mapFirestoreError(e));
    } catch (e) {
      await _authDataSource.signOut();
      if (kDebugMode) debugPrint('Shop/Store login error: $e');
      rethrow;
    }
  }

  Future<UserEntity> _completeShopLogin({
    required String uid,
    required String email,
    Map<String, dynamic>? userData,
  }) async {
    if (userData != null && userData['role'] == UserRole.store.label) {
      await _authDataSource.signOut();
      throw Exception(
        'This email is registered as Store admin. Please use Store login.',
      );
    }

    var shop = await _resolveShopForLogin(
      uid: uid,
      email: email,
      shopId: userData?['shopId'] as String?,
    );

    if (shop == null) {
      shop = await _bootstrapShopForAuthUser(uid: uid, email: email);
    }

    if (shop == null) {
      await _authDataSource.signOut();
      throw Exception(
        'Shop not found for $email. '
        'Ask the store admin to add your shop in Store Panel → Menu → Shops '
        'using this exact email and password.',
      );
    }

    if (shop.status == ShopStatus.blocked) {
      await _authDataSource.signOut();
      throw Exception('Your shop account is blocked. Contact store admin.');
    }

    await _authDataSource.saveUserData(
      uid: uid,
      email: email,
      role: UserRole.shop,
      shopId: shop.id,
    );

    if (shop.authUid == null || shop.authUid != uid) {
      await _firestoreDataSource.updateShop(shop.id, shop.copyWithAuthUid(uid));
    }

    await _localStorage.saveSession(
      userId: uid,
      email: email,
      role: UserRole.shop,
      shopId: shop.id,
      shopName: shop.shopName,
    );

    return UserEntity(
      uid: uid,
      email: email,
      role: UserRole.shop,
      shopId: shop.id,
      shopName: shop.shopName,
    );
  }

  Future<UserEntity> _completeStoreLogin({
    required String uid,
    required String email,
    Map<String, dynamic>? userData,
  }) async {
    if (userData != null && userData['role'] == UserRole.shop.label) {
      await _authDataSource.signOut();
      throw Exception(
        'This email is registered as a Shop account. Please use Shop login.',
      );
    }

    await _authDataSource.saveUserData(
      uid: uid,
      email: email,
      role: UserRole.store,
    );

    await _localStorage.saveSession(
      userId: uid,
      email: email,
      role: UserRole.store,
    );

    return UserEntity(uid: uid, email: email, role: UserRole.store);
  }

  Future<ShopModel?> _resolveShopForLogin({
    required String uid,
    required String email,
    String? shopId,
  }) async {
    if (shopId != null && shopId.isNotEmpty) {
      final shop = await _firestoreDataSource.getShopById(shopId);
      if (shop != null) return shop;
    }

    final byEmail = await _firestoreDataSource.getShopByEmail(email);
    if (byEmail != null) return byEmail;

    return _firestoreDataSource.getShopByAuthUid(uid);
  }

  /// Creates a Firestore shop record when Firebase Auth exists but no shop doc
  /// was created (e.g. user added manually in Firebase Console).
  Future<ShopModel?> _bootstrapShopForAuthUser({
    required String uid,
    required String email,
  }) async {
    final normalizedEmail = EmailUtils.normalize(email);
    final shopName = normalizedEmail.split('@').first;

    if (kDebugMode) {
      debugPrint(
        'Creating missing shop document for $normalizedEmail (auth uid: $uid)',
      );
    }

    final model = ShopModel(
      id: '',
      shopName: shopName.isEmpty ? 'Shop' : shopName,
      ownerName: 'Shop Owner',
      email: normalizedEmail,
      phone: '',
      address: '',
      status: ShopStatus.active,
      createdAt: DateTime.now(),
      authUid: uid,
    );

    try {
      final shopId = await _firestoreDataSource.addShop(model);
      return ShopModel(
        id: shopId,
        shopName: model.shopName,
        ownerName: model.ownerName,
        email: model.email,
        phone: model.phone,
        address: model.address,
        status: model.status,
        createdAt: model.createdAt,
        authUid: uid,
      );
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to bootstrap shop for $normalizedEmail: ${e.code}');
      }
      return null;
    }
  }

  @override
  Future<void> logout() async {
    await _authDataSource.signOut();
    await _localStorage.clearSession();
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final firebaseUser = _authDataSource.currentUser;
    if (firebaseUser != null) {
      final userData = await _authDataSource.getUserData(firebaseUser.uid);
      if (userData != null) {
        return UserEntity(
          uid: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          role: UserRoleExt.fromString(userData['role'] ?? 'store'),
          shopId: userData['shopId'],
          shopName: _localStorage.getShopName(),
        );
      }
    }

    if (!_localStorage.isLoggedIn()) return null;

    return UserEntity(
      uid: _localStorage.getUserId() ?? '',
      email: _localStorage.getUserEmail() ?? '',
      role: _localStorage.getUserRole() ?? UserRole.store,
      shopId: _localStorage.getShopId(),
      shopName: _localStorage.getShopName(),
    );
  }

  @override
  Future<UserEntity?> validateSession() async {
    final user = await getCurrentUser();
    if (user == null) return null;

    if (user.role == UserRole.shop) {
      final email = EmailUtils.normalize(user.email);
      var shop = await _resolveShopForLogin(
        uid: user.uid,
        email: email,
        shopId: user.shopId,
      );
      if (shop == null) {
        shop = await _bootstrapShopForAuthUser(uid: user.uid, email: email);
      }
      if (shop == null) {
        await logout();
        throw Exception(
          'Shop account not found for $email. '
          'Ask the store admin to add your shop in Store Panel → Menu → Shops.',
        );
      }
      if (shop.status == ShopStatus.blocked) {
        await logout();
        throw Exception('Your shop account is blocked. Contact store admin.');
      }
      return UserEntity(
        uid: user.uid,
        email: user.email,
        role: user.role,
        shopId: shop.id,
        shopName: shop.shopName,
      );
    }
    return user;
  }

  @override
  Future<bool> isLoggedIn() => Future.value(_localStorage.isLoggedIn());

  @override
  Future<UserRole?> getSavedRole() => Future.value(_localStorage.getUserRole());

  @override
  Future<void> createShopAuthAccount({
    required String email,
    required String password,
    required String shopId,
  }) async {
    final normalizedEmail = EmailUtils.normalize(email);

    try {
      final credential = await _authDataSource.createUserWithEmailPassword(
        email: normalizedEmail,
        password: password,
      );
      await _linkShopAuthUser(
        uid: credential.user!.uid,
        email: normalizedEmail,
        shopId: shopId,
      );
      await _authDataSource.signOut();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        // Auth user already exists (e.g. created manually in Firebase Console).
        // Sign in with the provided password and link to the shop.
        final credential = await _authDataSource.signInWithEmailPassword(
          email: normalizedEmail,
          password: password,
        );
        await _linkShopAuthUser(
          uid: credential.user!.uid,
          email: normalizedEmail,
          shopId: shopId,
        );
        await _authDataSource.signOut();
        return;
      }
      throw Exception(_mapAuthError(e));
    }
  }

  Future<void> _linkShopAuthUser({
    required String uid,
    required String email,
    required String shopId,
  }) async {
    await _authDataSource.saveUserData(
      uid: uid,
      email: email,
      role: UserRole.shop,
      shopId: shopId,
    );
    final shop = await _firestoreDataSource.getShopById(shopId);
    if (shop != null) {
      await _firestoreDataSource.updateShop(shopId, shop.copyWithAuthUid(uid));
    }
  }

  String _mapFirestoreError(FirebaseException e) {
    if (e.code == 'permission-denied') {
      return 'Firestore access denied. In Firebase Console → Firestore → Rules, '
          'allow authenticated users to read/write, then try again.';
    }
    return e.message ?? 'Database error (${e.code}).';
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password. '
            'If you were added by the store admin, use the exact email and password they set.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'email-already-in-use':
        return 'Email is already registered.';
      case 'weak-password':
        return 'Password is too weak.';
      default:
        return e.message ?? 'Authentication failed.';
    }
  }
}
