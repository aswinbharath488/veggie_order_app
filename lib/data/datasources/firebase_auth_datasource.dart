import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_enums.dart';
import '../../core/utils/email_utils.dart';

class FirebaseAuthDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  FirebaseAuthDataSource({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signInWithEmailPassword({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: EmailUtils.normalize(email),
      password: password,
    );
  }

  Future<UserCredential> createUserWithEmailPassword({
    required String email,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: EmailUtils.normalize(email),
      password: password,
    );
  }

  Future<void> signOut() => _auth.signOut();

  Future<Map<String, dynamic>?> getUserData(String uid) async {
    final doc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .get();
    return doc.data();
  }

  Future<void> saveUserData({
    required String uid,
    required String email,
    required UserRole role,
    String? shopId,
  }) {
    return _firestore.collection(AppConstants.usersCollection).doc(uid).set({
      'email': EmailUtils.normalize(email),
      'role': role.label,
      if (shopId != null) 'shopId': shopId,
    }, SetOptions(merge: true));
  }
}
