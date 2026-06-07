import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_enums.dart';

class LocalStorageDataSource {
  final SharedPreferences _prefs;

  LocalStorageDataSource(this._prefs);

  Future<void> saveSession({
    required String userId,
    required String email,
    required UserRole role,
    String? shopId,
    String? shopName,
  }) async {
    await _prefs.setBool(AppConstants.keyIsLoggedIn, true);
    await _prefs.setString(AppConstants.keyUserId, userId);
    await _prefs.setString(AppConstants.keyUserEmail, email);
    await _prefs.setString(AppConstants.keyUserRole, role.label);
    if (shopId != null) {
      await _prefs.setString(AppConstants.keyShopId, shopId);
    }
    if (shopName != null) {
      await _prefs.setString(AppConstants.keyShopName, shopName);
    }
  }

  Future<void> clearSession() async {
    await _prefs.remove(AppConstants.keyIsLoggedIn);
    await _prefs.remove(AppConstants.keyUserId);
    await _prefs.remove(AppConstants.keyUserEmail);
    await _prefs.remove(AppConstants.keyUserRole);
    await _prefs.remove(AppConstants.keyShopId);
    await _prefs.remove(AppConstants.keyShopName);
  }

  bool isLoggedIn() => _prefs.getBool(AppConstants.keyIsLoggedIn) ?? false;

  String? getUserId() => _prefs.getString(AppConstants.keyUserId);

  String? getUserEmail() => _prefs.getString(AppConstants.keyUserEmail);

  UserRole? getUserRole() {
    final role = _prefs.getString(AppConstants.keyUserRole);
    if (role == null) return null;
    return UserRoleExt.fromString(role);
  }

  String? getShopId() => _prefs.getString(AppConstants.keyShopId);

  String? getShopName() => _prefs.getString(AppConstants.keyShopName);
}
