import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/theme/shop_theme.dart';
import '../../providers/order_provider.dart';
import 'widgets/shop_header.dart';

class ShopEditOrderScreen extends StatefulWidget {
  const ShopEditOrderScreen({super.key});

  @override
  State<ShopEditOrderScreen> createState() => _ShopEditOrderScreenState();
}

class _ShopEditOrderScreenState extends State<ShopEditOrderScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, provider, _) {
        var items = provider.cartItems;
        if (_query.isNotEmpty) {
          items = items
              .where(
                (i) => i.vegetable.name.toLowerCase().contains(
                  _query.toLowerCase(),
                ),
              )
              .toList();
        }

        return Scaffold(
          backgroundColor: ShopColors.background,
          appBar: const ShopAppBar(title: 'Edit Order'),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: ShopDecorations.input('Search...'),
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const Center(child: Text('No items in cart'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: ShopDecorations.card,
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: ShopColors.bannerGreen,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.eco,
                                        color: ShopColors.bannerGreenText,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        item.vegetable.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () =>
                                          provider.removeFromCart(item),
                                      child: const Icon(
                                        Icons.close,
                                        color: ShopColors.danger,
                                        size: 20,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    ...[
                                      VegetableUnit.kg,
                                      VegetableUnit.box,
                                      VegetableUnit.bag,
                                    ].map((u) {
                                      final sel = item.selectedUnit == u;
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          right: 6,
                                        ),
                                        child: GestureDetector(
                                          onTap: () => provider
                                              .updateCartItemUnit(item, u),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: sel
                                                    ? ShopColors.primary
                                                    : ShopColors.border,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                            child: Text(
                                              u.label.toLowerCase(),
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: sel
                                                    ? ShopColors.primary
                                                    : ShopColors.textSecondary,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                    const Spacer(),
                                    _QtyBtn(
                                      icon: Icons.remove,
                                      onTap: () =>
                                          provider.decreaseQuantity(item),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      child: Text(
                                        item.quantity.toString().padLeft(
                                          2,
                                          '0',
                                        ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    _QtyBtn(
                                      icon: Icons.add,
                                      onTap: () {
                                        provider.increaseQuantity(item);
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ShopColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: const Text('Confirm Order'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _QtyBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          border: Border.all(color: ShopColors.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18),
      ),
    );
  }
}
