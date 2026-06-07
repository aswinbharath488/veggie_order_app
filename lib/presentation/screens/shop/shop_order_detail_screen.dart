import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/theme/shop_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/error_widget.dart';
import '../../../domain/entities/order_entity.dart';
import '../../providers/order_provider.dart';
import 'widgets/shop_header.dart';

class ShopOrderDetailScreen extends StatelessWidget {
  final OrderEntity order;

  const ShopOrderDetailScreen({super.key, required this.order});

  Future<void> _cancelOrder(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Cancel Order',
          style: TextStyle(
            color: ShopColors.danger,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'Are you sure you want to cancel this order?',
          style: TextStyle(color: ShopColors.textSecondary),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: ShopColors.danger,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    final provider = context.read<OrderProvider>();
    final success = await provider.cancelOrder(order.id);

    if (context.mounted) {
      if (success) {
        showSuccessSnackBar(context, 'Order cancelled.');
        Navigator.pop(context);
      } else {
        showErrorSnackBar(context, provider.error ?? 'Cannot cancel order.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final canCancel = order.status == OrderStatus.pending;
    final totalItems = order.items.fold(0, (s, i) => s + i.quantity);

    return Scaffold(
      backgroundColor: ShopColors.background,
      appBar: const ShopAppBar(title: 'Order Details'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: ShopDecorations.card,
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: ShopColors.summaryBlue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.storefront,
                      color: ShopColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.shopName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          AppConstants.storeAddress,
                          style: TextStyle(
                            fontSize: 12,
                            color: ShopColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: ShopDecorations.card,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '1. ${order.orderId}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: ShopColors.statusOrdered,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          order.status == OrderStatus.pending
                              ? 'Ordered'
                              : order.status.label,
                          style: const TextStyle(
                            fontSize: 12,
                            color: ShopColors.statusOrderedText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${order.items.length} Items',
                    style: const TextStyle(color: ShopColors.textSecondary),
                  ),
                  Text(
                    DateFormatter.formatDateTime(order.createdAt),
                    style: const TextStyle(
                      fontSize: 12,
                      color: ShopColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Ordered items',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            ...order.items.asMap().entries.map((e) {
              final item = e.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(child: Text('${e.key + 1} ${item.vegetableName}')),
                    Text('${item.quantity} ${item.unit.label}'),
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
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            if (order.status == OrderStatus.pending) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: ShopColors.statusOrdered,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Your order is pending. The store will process it soon.',
                  style: TextStyle(
                    color: ShopColors.statusOrderedText,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
            if (canCancel) ...[
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _cancelOrder(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ShopColors.danger,
                    side: const BorderSide(color: ShopColors.danger),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: const Text('Cancel Order'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
