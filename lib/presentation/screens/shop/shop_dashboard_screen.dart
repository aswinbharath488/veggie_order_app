import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/shop_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/vegetable_provider.dart';
import 'shop_home_screen.dart';
import 'shop_profile_screen.dart';
import 'shop_previous_order_screen.dart';
import 'widgets/shop_header.dart';

class ShopDashboardScreen extends StatefulWidget {
  const ShopDashboardScreen({super.key});

  @override
  State<ShopDashboardScreen> createState() => _ShopDashboardScreenState();
}

class _ShopDashboardScreenState extends State<ShopDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VegetableProvider>().startListening();
      final shopId = context.read<AppAuthProvider>().user?.shopId;
      if (shopId != null) {
        context.read<OrderProvider>().startListeningShop(shopId);
      }
    });
  }

  void _openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ShopPreviousOrderScreen()),
    );
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ShopProfileScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<OrderProvider>().cartItemCount;
    final hasCart = cartCount > 0;

    return Scaffold(
      backgroundColor: ShopColors.background,
      body: Column(
        children: [
          ShopHeader(
            cartCount: cartCount,
            onCartTap: _openCart,
            onProfileTap: _openProfile,
          ),
          const Expanded(child: ShopHomeScreen()),
        ],
      ),
      bottomNavigationBar: hasCart
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton.icon(
                  onPressed: _openCart,
                  icon: const Icon(Icons.shopping_cart, color: Colors.white),
                  label: const Text(
                    'ഓർഡർ ചെയ്യുക',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ShopColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
