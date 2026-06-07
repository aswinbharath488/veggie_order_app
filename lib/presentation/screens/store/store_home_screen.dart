import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/theme/store_theme.dart';
import '../../providers/order_provider.dart';
import 'store_order_detail_screen.dart';
import 'widgets/store_order_card.dart';

class StoreHomeScreen extends StatelessWidget {
  final VoidCallback? onViewAllOrders;

  const StoreHomeScreen({super.key, this.onViewAllOrders});

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, provider, _) {
        final orders = provider.orders;
        final pending = orders
            .where((o) => o.status == OrderStatus.pending)
            .length;
        final completed = orders
            .where((o) => o.status == OrderStatus.approved)
            .length;

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              StoreStatCards(
                scheduled: pending,
                orders: orders.length,
                completed: completed,
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Orders',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    GestureDetector(
                      onTap: onViewAllOrders,
                      child: const Text(
                        'View All',
                        style: TextStyle(
                          color: StoreColors.linkBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (provider.isLoading && orders.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (orders.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      'No orders yet',
                      style: TextStyle(color: StoreColors.textSecondary),
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: orders.take(5).toList().asMap().entries.map((e) {
                      return StoreOrderCard(
                        order: e.value,
                        index: e.key + 1,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                StoreOrderDetailScreen(order: e.value),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              const SizedBox(height: 80),
            ],
          ),
        );
      },
    );
  }
}
