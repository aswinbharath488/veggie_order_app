import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/constants/store_assets.dart';
import '../../../core/theme/store_theme.dart';
import '../../../core/widgets/store_asset_icon.dart';
import '../../providers/order_provider.dart';
import '../../providers/shop_provider.dart';
import 'widgets/store_header.dart';
import 'widgets/store_order_card.dart';

class StoreSalesReportScreen extends StatefulWidget {
  const StoreSalesReportScreen({super.key});

  @override
  State<StoreSalesReportScreen> createState() => _StoreSalesReportScreenState();
}

class _StoreSalesReportScreenState extends State<StoreSalesReportScreen> {
  String? _selectedShop;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StoreColors.background,
      appBar: const StoreAppBar(title: 'Sales Report'),
      body: Consumer2<OrderProvider, ShopProvider>(
        builder: (context, orderProvider, shopProvider, _) {
          var orders = orderProvider.orders;
          if (_selectedShop != null && _selectedShop != 'All') {
            orders = orders.where((o) => o.shopName == _selectedShop).toList();
          }

          final completed = orders
              .where((o) => o.status == OrderStatus.approved)
              .length;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: _FilterButton(
                        asset: StoreAssets.shops,
                        label: 'Filter by Shop',
                        onTap: () => _showShopFilter(context, shopProvider),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _FilterButton(
                        asset: StoreAssets.calendar,
                        label: 'Filter by Date',
                        onTap: () => _showDatePicker(context),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        label: 'Total Orders',
                        count: orders.length,
                        color: StoreColors.totalOrdersBlue,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SummaryCard(
                        label: 'Complete Orders',
                        count: completed,
                        color: StoreColors.completeOrdersGreen,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: orders.isEmpty
                    ? const Center(
                        child: Text(
                          'No sales data',
                          style: TextStyle(color: StoreColors.textSecondary),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: orders.length,
                        itemBuilder: (context, index) {
                          return StoreOrderCard(
                            order: orders[index],
                            index: index + 1,
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showShopFilter(BuildContext context, ShopProvider shopProvider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final shops = ['All', ...shopProvider.shops.map((s) => s.shopName)];
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Stores',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              ...shops.map(
                (s) => ListTile(
                  title: Text(s),
                  tileColor:
                      _selectedShop == s ||
                          (_selectedShop == null && s == 'All')
                      ? StoreColors.totalOrdersBlue
                      : null,
                  onTap: () {
                    setState(() => _selectedShop = s == 'All' ? null : s);
                    Navigator.pop(ctx);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showDatePicker(BuildContext context) async {
    await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
  }
}

class _FilterButton extends StatelessWidget {
  final String asset;
  final String label;
  final VoidCallback onTap;

  const _FilterButton({
    required this.asset,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: StoreColors.filterBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            StoreAssetIcon(
              asset: asset,
              size: 18,
              color: StoreColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 12),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, size: 18),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _SummaryCard({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(
            '$count',
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
