import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/theme/shop_theme.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../domain/entities/vegetable_entity.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/vegetable_provider.dart';

class ShopHomeScreen extends StatefulWidget {
  const ShopHomeScreen({super.key});

  @override
  State<ShopHomeScreen> createState() => _ShopHomeScreenState();
}

class _ShopHomeScreenState extends State<ShopHomeScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  final Map<String, VegetableUnit> _selectedUnits = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  VegetableUnit _unitFor(VegetableEntity v) => _selectedUnits[v.id] ?? v.unit;

  @override
  Widget build(BuildContext context) {
    final shopName =
        context.watch<AppAuthProvider>().user?.shopName ?? 'My Shop';

    return Consumer2<VegetableProvider, OrderProvider>(
      builder: (context, vegProvider, orderProvider, _) {
        var vegetables = vegProvider.vegetables;
        if (_searchQuery.isNotEmpty) {
          vegetables = vegetables
              .where(
                (v) =>
                    v.name.toLowerCase().contains(_searchQuery.toLowerCase()),
              )
              .toList();
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '$shopName · ${AppConstants.storeAddress}',
                      style: const TextStyle(fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ShopColors.primary,
                      side: const BorderSide(color: ShopColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                    ),
                    child: const Text(
                      'Change store',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _Banner(
                color: ShopColors.bannerYellow,
                textColor: ShopColors.bannerYellowText,
                icon: Icons.access_time,
                text: 'Order in advance.',
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GestureDetector(
                onTap: () {
                  orderProvider.repeatLastOrder();
                  if (orderProvider.error != null) {
                    showErrorSnackBar(context, orderProvider.error!);
                  } else {
                    showSuccessSnackBar(context, 'Last order added to cart.');
                  }
                },
                child: _Banner(
                  color: ShopColors.bannerGreen,
                  textColor: ShopColors.bannerGreenText,
                  icon: Icons.replay,
                  text: 'Repeat the last order.',
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: ShopDecorations.input('Search...'),
              ),
            ),
            Expanded(
              child: vegProvider.isLoading && vegetables.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : vegetables.isEmpty
                  ? const Center(
                      child: Text(
                        'No vegetables found',
                        style: TextStyle(color: ShopColors.textSecondary),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: vegetables.length,
                      itemBuilder: (context, index) {
                        final veg = vegetables[index];
                        final cartItem = orderProvider.getCartItem(veg.id);
                        final isAvailable =
                            veg.status == VegetableStatus.available &&
                            veg.stockQuantity > 0;
                        return _ProductCard(
                          vegetable: veg,
                          selectedUnit: _unitFor(veg),
                          cartItem: cartItem,
                          isAvailable: isAvailable,
                          onUnitChanged: (u) =>
                              setState(() => _selectedUnits[veg.id] = u),
                          onAdd: () {
                            orderProvider.addToCart(veg, unit: _unitFor(veg));
                            if (orderProvider.error != null) {
                              showErrorSnackBar(context, orderProvider.error!);
                            }
                          },
                          onIncrease: () {
                            if (cartItem != null) {
                              orderProvider.increaseQuantity(cartItem);
                              if (orderProvider.error != null) {
                                showErrorSnackBar(
                                  context,
                                  orderProvider.error!,
                                );
                              }
                            }
                          },
                          onDecrease: () {
                            if (cartItem != null) {
                              orderProvider.decreaseQuantity(cartItem);
                            }
                          },
                          onRemove: () {
                            if (cartItem != null) {
                              orderProvider.removeFromCart(cartItem);
                            }
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _Banner extends StatelessWidget {
  final Color color;
  final Color textColor;
  final IconData icon;
  final String text;

  const _Banner({
    required this.color,
    required this.textColor,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: textColor, size: 20),
          const SizedBox(width: 10),
          Text(
            text,
            style: TextStyle(color: textColor, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final VegetableEntity vegetable;
  final VegetableUnit selectedUnit;
  final CartItem? cartItem;
  final bool isAvailable;
  final ValueChanged<VegetableUnit> onUnitChanged;
  final VoidCallback onAdd;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;

  const _ProductCard({
    required this.vegetable,
    required this.selectedUnit,
    required this.cartItem,
    required this.isAvailable,
    required this.onUnitChanged,
    required this.onAdd,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
  });

  static const _unitOptions = [
    VegetableUnit.kg,
    VegetableUnit.bag,
    VegetableUnit.box,
  ];

  @override
  Widget build(BuildContext context) {
    final inCart = cartItem != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: ShopDecorations.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: ShopColors.bannerGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.eco, color: ShopColors.bannerGreenText),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vegetable.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    if (inCart)
                      Text(
                        '${cartItem!.selectedUnit.label} ${cartItem!.quantity}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: ShopColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (inCart)
                GestureDetector(
                  onTap: onRemove,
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
              ..._unitOptions.map((u) {
                final sel = selectedUnit == u;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: GestureDetector(
                    onTap: isAvailable ? () => onUnitChanged(u) : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: sel ? Colors.white : ShopColors.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: sel ? ShopColors.primary : ShopColors.border,
                        ),
                      ),
                      child: Text(
                        u.label.toLowerCase(),
                        style: TextStyle(
                          fontSize: 12,
                          color: sel
                              ? ShopColors.primary
                              : ShopColors.textSecondary,
                          fontWeight: sel ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const Spacer(),
              if (!isAvailable)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: ShopColors.outOfStock,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Out of Stock',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                )
              else if (inCart)
                Row(
                  children: [
                    _QtyBtn(icon: Icons.remove, onTap: onDecrease),
                    Container(
                      width: 36,
                      alignment: Alignment.center,
                      child: Text(
                        cartItem!.quantity.toString().padLeft(2, '0'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    _QtyBtn(icon: Icons.add, onTap: onIncrease),
                  ],
                )
              else
                OutlinedButton(
                  onPressed: onAdd,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ShopColors.primary,
                    side: const BorderSide(color: ShopColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                  ),
                  child: const Text('Add'),
                ),
            ],
          ),
        ],
      ),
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
