import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/store_theme.dart';
import '../../providers/order_provider.dart';
import '../../providers/shop_provider.dart';
import '../../providers/vegetable_provider.dart';
import 'store_home_screen.dart';
import 'store_menu_screen.dart';
import 'store_orders_screen.dart';
import 'store_profile_screen.dart';
import 'store_vegetables_screen.dart';
import 'widgets/store_bottom_nav.dart';
import 'widgets/store_header.dart';

class StoreDashboardScreen extends StatefulWidget {
  const StoreDashboardScreen({super.key});

  @override
  State<StoreDashboardScreen> createState() => _StoreDashboardScreenState();
}

class _StoreDashboardScreenState extends State<StoreDashboardScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VegetableProvider>().startListening();
      context.read<ShopProvider>().startListening();
      context.read<OrderProvider>().startListeningAll();
    });
  }

  void _openMenu() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const StoreMenuScreen()),
    );
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const StoreProfileScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StoreColors.background,
      body: Column(
        children: [
          if (_currentIndex == 0)
            StoreHeader(onMenuTap: _openMenu, onProfileTap: _openProfile),
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: [
                StoreHomeScreen(
                  onViewAllOrders: () => setState(() => _currentIndex = 2),
                ),
                const StoreVegetablesScreen(),
                const StoreOrdersScreen(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: StoreBottomNav(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}
