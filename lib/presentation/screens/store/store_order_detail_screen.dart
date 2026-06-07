import 'package:flutter/material.dart';

import 'package:intl/intl.dart';

import 'package:provider/provider.dart';

import '../../../core/constants/app_enums.dart';

import '../../../core/constants/store_assets.dart';

import '../../../core/theme/store_theme.dart';

import '../../../core/widgets/error_widget.dart';

import '../../../core/widgets/store_asset_icon.dart';

import '../../../domain/entities/order_entity.dart';

import '../../providers/order_provider.dart';

import 'widgets/store_header.dart';

class StoreOrderDetailScreen extends StatelessWidget {
  final OrderEntity order;

  const StoreOrderDetailScreen({super.key, required this.order});

  Future<void> _updateStatus(BuildContext context, OrderStatus status) async {
    final provider = context.read<OrderProvider>();

    final success = await provider.updateOrderStatus(order.id, status);

    if (context.mounted) {
      if (success) {
        showSuccessSnackBar(context, 'Order ${status.label.toLowerCase()}.');

        Navigator.pop(context);
      } else {
        showErrorSnackBar(context, provider.error ?? 'Failed to update.');
      }
    }
  }

  String _formatOrderDate(DateTime date) {
    return DateFormat('dd/MM/yyyy, hh:mma').format(date).toLowerCase();
  }

  int get _totalItems =>
      order.items.fold(0, (sum, item) => sum + item.quantity);

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    final isPending = order.status == OrderStatus.pending;

    final isApproved = order.status == OrderStatus.approved;

    return Scaffold(
      backgroundColor: StoreColors.surface,

      appBar: const StoreAppBar(title: 'Order Details'),

      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Container(
                    padding: const EdgeInsets.all(16),

                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F4FF),

                      borderRadius: BorderRadius.circular(14),

                      border: Border.all(
                        color: StoreColors.linkBlue.withValues(alpha: 0.25),
                      ),
                    ),

                    child: Column(
                      children: [
                        _SummaryRow(
                          label: 'Order ID',

                          value: order.orderId,

                          valueColor: StoreColors.linkBlue,
                        ),

                        const SizedBox(height: 12),

                        _SummaryRow(
                          label: 'Shop',

                          value: order.shopName,

                          iconAsset: StoreAssets.shops,
                        ),

                        const SizedBox(height: 12),

                        _SummaryRow(
                          label: 'Order Date',

                          value: _formatOrderDate(order.createdAt),

                          iconAsset: StoreAssets.calendar,
                        ),

                        const SizedBox(height: 12),

                        _SummaryRow(
                          label: 'Items',

                          value: '${order.items.length} Items',

                          iconAsset: StoreAssets.orders,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Ordered items',

                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),

                  const SizedBox(height: 12),

                  ...order.items.asMap().entries.map((e) {
                    final item = e.value;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),

                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${e.key + 1} ${item.vegetableName}',

                              style: const TextStyle(fontSize: 14),
                            ),
                          ),

                          Text(
                            '${item.quantity} ${item.unit.label}',

                            style: const TextStyle(
                              fontSize: 14,

                              color: StoreColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,

                      vertical: 14,
                    ),

                    decoration: BoxDecoration(
                      color: StoreColors.filterBg,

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
                          _totalItems.toString().padLeft(2, '0'),

                          style: const TextStyle(
                            fontWeight: FontWeight.bold,

                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,

                    child: OutlinedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Shop must edit the order from their app.',
                            ),
                          ),
                        );
                      },

                      style: OutlinedButton.styleFrom(
                        foregroundColor: StoreColors.textPrimary,

                        side: const BorderSide(color: StoreColors.border),

                        padding: const EdgeInsets.symmetric(vertical: 14),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),

                      child: const Text(
                        'Edit Order',

                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (isPending || isApproved)
            SafeArea(
              top: false,

              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 12 + bottomPadding),

                child: Column(
                  children: [
                    if (isPending) ...[
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () =>
                                  _updateStatus(context, OrderStatus.rejected),

                              style: OutlinedButton.styleFrom(
                                foregroundColor: StoreColors.danger,

                                side: const BorderSide(
                                  color: StoreColors.danger,
                                ),

                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),

                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                              ),

                              child: const Text('Reject Order'),
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: OutlinedButton(
                              onPressed: () =>
                                  _updateStatus(context, OrderStatus.approved),

                              style: OutlinedButton.styleFrom(
                                foregroundColor: StoreColors.textPrimary,

                                side: const BorderSide(
                                  color: StoreColors.textPrimary,
                                ),

                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),

                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                              ),

                              child: const Text('Approve'),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      SizedBox(
                        width: double.infinity,

                        height: 52,

                        child: ElevatedButton(
                          onPressed: () =>
                              _updateStatus(context, OrderStatus.approved),

                          style: ElevatedButton.styleFrom(
                            backgroundColor: StoreColors.dark,

                            foregroundColor: Colors.white,

                            elevation: 0,

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),

                          child: const Text(
                            'Completed',

                            style: TextStyle(
                              fontSize: 16,

                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ] else ...[
                      SizedBox(
                        width: double.infinity,

                        height: 52,

                        child: ElevatedButton(
                          onPressed: null,

                          style: ElevatedButton.styleFrom(
                            backgroundColor: StoreColors.dark,

                            disabledBackgroundColor: StoreColors.dark,

                            disabledForegroundColor: Colors.white,

                            elevation: 0,

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),

                          child: const Text(
                            'Completed',

                            style: TextStyle(
                              fontSize: 16,

                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;

  final String value;

  final String? iconAsset;

  final Color? valueColor;

  const _SummaryRow({
    required this.label,

    required this.value,

    this.iconAsset,

    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        if (iconAsset != null) ...[
          StoreAssetIcon(
            asset: iconAsset!,

            size: 18,

            color: StoreColors.textSecondary,
          ),

          const SizedBox(width: 6),
        ],

        Text(
          label,

          style: const TextStyle(
            color: StoreColors.textSecondary,

            fontSize: 14,
          ),
        ),

        const Spacer(),

        Flexible(
          child: Text(
            value,

            textAlign: TextAlign.right,

            style: TextStyle(
              fontWeight: FontWeight.w600,

              fontSize: 14,

              color: valueColor ?? StoreColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
