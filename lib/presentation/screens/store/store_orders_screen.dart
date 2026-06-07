import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/theme/store_theme.dart';
import '../../../domain/entities/order_entity.dart';
import '../../providers/order_provider.dart';
import 'store_order_detail_screen.dart';
import 'widgets/store_order_card.dart';

enum _OrderFilter { pending, approved, rejected, completed }

class StoreOrdersScreen extends StatefulWidget {
  const StoreOrdersScreen({super.key});

  @override
  State<StoreOrdersScreen> createState() => _StoreOrdersScreenState();
}

class _StoreOrdersScreenState extends State<StoreOrdersScreen> {
  _OrderFilter _filter = _OrderFilter.pending;

  List<OrderEntity> _filtered(List<OrderEntity> orders) {
    switch (_filter) {
      case _OrderFilter.pending:
        return orders.where((o) => o.status == OrderStatus.pending).toList();
      case _OrderFilter.approved:
        return orders.where((o) => o.status == OrderStatus.approved).toList();
      case _OrderFilter.rejected:
        return orders.where((o) => o.status == OrderStatus.rejected).toList();
      case _OrderFilter.completed:
        return orders
            .where(
              (o) =>
                  o.status == OrderStatus.approved ||
                  o.status == OrderStatus.cancelled,
            )
            .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, provider, _) {
        final filtered = _filtered(provider.orders);

        final bottomPadding = MediaQuery.of(context).padding.bottom;

        return SafeArea(
          top: false,
          bottom: false,
          child: Column(
            children: [
              const SizedBox(height: 16),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  clipBehavior: Clip.none,
                  children: _OrderFilter.values.map((f) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => setState(() => _filter = f),
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: _filter == f
                                  ? StoreColors.surface
                                  : StoreColors.filterBg,
                              borderRadius: BorderRadius.circular(24),
                              border: _filter == f
                                  ? Border.all(
                                      color: StoreColors.textPrimary,
                                      width: 1.5,
                                    )
                                  : null,
                            ),
                            child: Text(
                              _label(f),
                              style: TextStyle(
                                fontWeight: _filter == f
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: provider.isLoading && provider.orders.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : filtered.isEmpty
                    ? const Center(
                        child: Text(
                          'No orders found',
                          style: TextStyle(color: StoreColors.textSecondary),
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          8 + bottomPadding,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final order = filtered[index];
                          return StoreOrderCard(
                            order: order,
                            index: index + 1,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    StoreOrderDetailScreen(order: order),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _label(_OrderFilter f) {
    switch (f) {
      case _OrderFilter.pending:
        return 'Pending';
      case _OrderFilter.approved:
        return 'Approved';
      case _OrderFilter.rejected:
        return 'Rejected';
      case _OrderFilter.completed:
        return 'Completed';
    }
  }
}
