import 'package:flutter/material.dart';
import '../../../core/constants/store_assets.dart';
import '../../../core/theme/store_theme.dart';
import '../../../core/widgets/store_asset_icon.dart';
import 'add_edit_staff_screen.dart';
import 'widgets/store_header.dart';
import 'widgets/store_order_card.dart';

class _Staff {
  final String name;
  final String phone;
  final String role;

  const _Staff(this.name, this.phone, this.role);
}

class StoreStaffsScreen extends StatelessWidget {
  const StoreStaffsScreen({super.key});

  static const _staffs = [
    _Staff('Arun Kumar', '+91 98470 12345', 'Manager'),
    _Staff('Divya Menon', '+91 97456 78901', 'Billing'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StoreColors.background,
      appBar: const StoreAppBar(title: 'Staffs'),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: _staffs.length,
              itemBuilder: (context, index) {
                final staff = _staffs[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: StoreDecorations.card,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              staff.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              staff.phone,
                              style: const TextStyle(
                                color: StoreColors.textSecondary,
                              ),
                            ),
                            Text(
                              staff.role,
                              style: const TextStyle(
                                color: StoreColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: StoreAssetIcon(
                          asset: StoreAssets.edit,
                          size: 20,
                          color: StoreColors.textPrimary,
                        ),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AddEditStaffScreen(name: staff.name),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: StoreColors.danger,
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Staff record removed'),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: StoreDarkButton(
              label: '+ Add New Staff',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddEditStaffScreen()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
