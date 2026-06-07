import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/di/service_locator.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'presentation/screens/common/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await ServiceLocator.init();

  runApp(const VeggieOrderApp());
}

class VeggieOrderApp extends StatelessWidget {
  const VeggieOrderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ServiceLocator.createAuthProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => ServiceLocator.createVegetableProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => ServiceLocator.createShopProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => ServiceLocator.createOrderProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Plantlets',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
