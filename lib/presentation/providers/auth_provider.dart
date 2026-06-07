import 'package:flutter/foundation.dart';
import '../../core/constants/app_enums.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class AppAuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;

  AppAuthProvider(this._authRepository);

  UserEntity? _user;
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;

  UserEntity? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;
  bool get isInitialized => _isInitialized;
  UserRole? get userRole => _user?.role;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    try {
      final loggedIn = await _authRepository.isLoggedIn();
      if (loggedIn) {
        _user = await _authRepository.validateSession();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _authRepository.login(
        email: email,
        password: password,
        role: role,
      );
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authRepository.logout();
      _user = null;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
