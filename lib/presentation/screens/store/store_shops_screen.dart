import 'package:flutter/material.dart';
import '../../../core/constants/store_assets.dart';
import '../../../core/widgets/store_asset_icon.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/theme/store_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../domain/entities/shop_entity.dart';
import '../../providers/shop_provider.dart';
import 'add_edit_shop_screen.dart';
import 'widgets/store_header.dart';
import 'widgets/store_order_card.dart';

class StoreShopsScreen extends StatelessWidget {
  const StoreShopsScreen({super.key});

  Future<void> _confirmDeactivate(BuildContext context, ShopEntity shop) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Deactivate Shop',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to deactivate this Shop?',
          style: TextStyle(color: StoreColors.textSecondary),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: StoreColors.danger,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await context.read<ShopProvider>().toggleShopStatus(shop);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StoreColors.background,
      appBar: const StoreAppBar(title: 'Shops'),
      body: Consumer<ShopProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.shops.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              Expanded(
                child: provider.shops.isEmpty
                    ? const Center(
                        child: Text(
                          'No shops yet',
                          style: TextStyle(color: StoreColors.textSecondary),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                        itemCount: provider.shops.length,
                        itemBuilder: (context, index) {
                          final shop = provider.shops[index];
                          return _ShopCard(
                            shop: shop,
                            index: index + 1,
                            onEdit: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddEditShopScreen(shop: shop),
                              ),
                            ),
                            onToggle: () {
                              if (shop.status == ShopStatus.active) {
                                _confirmDeactivate(context, shop);
                              } else {
                                provider.toggleShopStatus(shop);
                              }
                            },
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: StoreDarkButton(
                  label: '+ Add New Shop',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddEditShopScreen(),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ShopCard extends StatelessWidget {
  final ShopEntity shop;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onToggle;

  const _ShopCard({
    required this.shop,
    required this.index,
    required this.onEdit,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = shop.status == ShopStatus.active;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: StoreDecorations.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$index. ${shop.shopName}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _Row('Contact Person', shop.ownerName),
          _Row('Mobile Number', shop.phone),
          _Row('Location', shop.address),
          _Row('Added Date', DateFormatter.formatDateTime(shop.createdAt)),
          const SizedBox(height: 12),
          Row(
            children: [
              OutlinedButton(
                onPressed: onEdit,
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StoreAssetIcon(
                      asset: StoreAssets.edit,
                      size: 16,
                      color: StoreColors.textPrimary,
                    ),
                    const SizedBox(width: 6),
                    const Text('Edit'),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? StoreColors.activeGreen
                      : StoreColors.inactiveRed,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isActive ? 'Active' : 'Inactive',
                      style: TextStyle(
                        fontSize: 13,
                        color: isActive
                            ? StoreColors.activeGreenText
                            : StoreColors.inactiveRedText,
                      ),
                    ),
                    Switch(
                      value: isActive,
                      onChanged: (_) => onToggle(),
                      activeThumbColor: StoreColors.completed,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;

  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                color: StoreColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
