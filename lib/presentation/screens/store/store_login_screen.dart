import 'package:flutter/material.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/theme/store_theme.dart';
import '../../../core/widgets/auth_login_screen.dart';

class StoreLoginScreen extends StatelessWidget {
  const StoreLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthLoginScreen(
      role: UserRole.store,
      panelTitle: 'Store Login',
      buttonColor: StoreColors.dark,
    );
  }
}
