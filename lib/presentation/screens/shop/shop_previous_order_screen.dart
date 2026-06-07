import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/constants/shop_assets.dart';
import '../../../core/theme/shop_theme.dart';
import '../../../core/widgets/error_widget.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import 'shop_edit_order_screen.dart';
import 'widgets/order_placed_sheet.dart';
import 'widgets/shop_header.dart';

class ShopPreviousOrderScreen extends StatelessWidget {
  const ShopPreviousOrderScreen({super.key});

  Future<void> _confirmOrder(BuildContext context) async {
    final auth = context.read<AppAuthProvider>();
    final orderProvider = context.read<OrderProvider>();
    final shopId = auth.user?.shopId;
    final shopName = auth.user?.shopName ?? 'Shop';

    if (shopId == null) {
      showErrorSnackBar(context, 'Shop not found. Please login again.');
      return;
    }

    final success = await orderProvider.placeOrder(
      shopId: shopId,
      shopName: shopName,
    );

    if (context.mounted) {
      if (success) {
        await OrderPlacedSheet.show(
          context,
          onDone: () => Navigator.pop(context),
        );
        if (context.mounted) {
          Navigator.pop(context);
        }
      } else {
        showErrorSnackBar(
          context,
          orderProvider.error ?? 'Failed to place order.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, provider, _) {
        final items = provider.cartItems;
        final totalItems = items.fold(0, (sum, item) => sum + item.quantity);

        return Scaffold(
          backgroundColor: ShopColors.background,
          appBar: const ShopAppBar(title: 'Previous Orders'),
          body: items.isEmpty
              ? const Center(
                  child: Text(
                    'Cart is empty',
                    style: TextStyle(color: ShopColors.textSecondary),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: ShopColors.summaryBlue,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              children: [
                                _SummaryRow(
                                  'Order ID',
                                  'New Order',
                                  valueColor: ShopColors.orderIdBlue,
                                ),
                                const SizedBox(height: 10),
                                _SummaryRow(
                                  'Store',
                                  AppConstants.brandName,
                                  iconAsset: ShopAssets.store,
                                ),
                                const SizedBox(height: 10),
                                _SummaryRow(
                                  'Items',
                                  '$totalItems Items',
                                  icon: Icons.inventory_2,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Ordered items',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...items.asMap().entries.map((e) {
                            final item = e.value;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${e.key + 1} ${item.vegetable.name}',
                                    ),
                                  ),
                                  Text(
                                    '${item.quantity} ${item.selectedUnit.label}',
                                    style: const TextStyle(
                                      color: ShopColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: ShopColors.background,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total Items',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  totalItems.toString().padLeft(2, '0'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ShopEditOrderScreen(),
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                              ),
                              child: const Text('Edit Order'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: provider.isPlacingOrder
                                  ? null
                                  : () => _confirmOrder(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ShopColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                              ),
                              child: provider.isPlacingOrder
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('Confirm Order'),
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

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final String? iconAsset;
  final Color? valueColor;

  const _SummaryRow(
    this.label,
    this.value, {
    this.icon,
    this.iconAsset,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (iconAsset != null) ...[
          Image.asset(iconAsset!, width: 18, height: 18),
          const SizedBox(width: 6),
        ] else if (icon != null) ...[
          Icon(icon, size: 18, color: ShopColors.textSecondary),
          const SizedBox(width: 6),
        ],
        Text(label, style: const TextStyle(color: ShopColors.textSecondary)),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: valueColor ?? ShopColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
