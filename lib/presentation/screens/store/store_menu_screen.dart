import 'package:flutter/material.dart';
import '../../../core/constants/store_assets.dart';
import '../../../core/theme/store_theme.dart';
import '../../../core/widgets/store_asset_icon.dart';
import 'store_sales_report_screen.dart';
import 'store_shops_screen.dart';
import 'store_staffs_screen.dart';
import 'widgets/store_header.dart';

class StoreMenuScreen extends StatelessWidget {
  const StoreMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StoreColors.background,
      appBar: const StoreAppBar(title: 'Menu'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _MenuTile(
            asset: StoreAssets.shops,
            title: 'Shops',
            subtitle: 'Manage registered shops',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StoreShopsScreen()),
            ),
          ),
          _MenuTile(
            asset: StoreAssets.staffs,
            title: 'Staffs',
            subtitle: 'Manage store staff members',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StoreStaffsScreen()),
            ),
          ),
          _MenuTile(
            asset: StoreAssets.salesReport,
            title: 'Sales Report',
            subtitle: 'View sales and order reports',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StoreSalesReportScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final String asset;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuTile({
    required this.asset,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: StoreDecorations.card,
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: StoreColors.filterBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: StoreAssetIcon(
              asset: asset,
              size: 22,
              color: StoreColors.textPrimary,
            ),
          ),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: StoreColors.textSecondary,
            fontSize: 12,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
