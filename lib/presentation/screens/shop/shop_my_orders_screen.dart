import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_enums.dart';
import '../../../core/theme/shop_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../domain/entities/order_entity.dart';
import '../../providers/order_provider.dart';
import 'shop_order_detail_screen.dart';
import 'widgets/shop_header.dart';

class ShopMyOrdersScreen extends StatefulWidget {
  const ShopMyOrdersScreen({super.key});

  @override
  State<ShopMyOrdersScreen> createState() => _ShopMyOrdersScreenState();
}

class _ShopMyOrdersScreenState extends State<ShopMyOrdersScreen> {
  bool _showScheduled = true;
  OrderStatus? _statusFilter;

  List<OrderEntity> _filtered(OrderProvider provider) {
    final orders = provider.orders;

    if (_statusFilter != null) {
      return orders.where((o) => o.status == _statusFilter).toList();
    }

    if (_showScheduled) {
      return orders
          .where(
            (o) =>
                o.status == OrderStatus.pending ||
                o.status == OrderStatus.approved,
          )
          .toList();
    }

    return orders;
  }

  int _scheduledCount(OrderProvider provider) => provider.orders
      .where(
        (o) =>
            o.status == OrderStatus.pending || o.status == OrderStatus.approved,
      )
      .length;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Consumer<OrderProvider>(
      builder: (context, provider, _) {
        final filtered = _filtered(provider);
        final scheduledCount = _scheduledCount(provider);

        return Scaffold(
          backgroundColor: ShopColors.surface,
          appBar: const ShopAppBar(title: 'My Orders'),
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: ShopColors.darkToggle,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ToggleTab(
                            label: 'Scheduled $scheduledCount',
                            selected: _showScheduled && _statusFilter == null,
                            onTap: () => setState(() {
                              _showScheduled = true;
                              _statusFilter = null;
                            }),
                          ),
                        ),
                        Expanded(
                          child: _ToggleTab(
                            label: 'Order ${provider.totalOrderCount}',
                            selected: !_showScheduled && _statusFilter == null,
                            onTap: () => setState(() {
                              _showScheduled = false;
                              _statusFilter = null;
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _FilterBtn(
                          icon: Icons.filter_list,
                          label: 'Filter by Store',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _FilterBtn(
                          icon: Icons.calendar_today_outlined,
                          label: 'Filter by Date',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    clipBehavior: Clip.none,
                    children: [
                      _StatusChip(
                        label: 'All',
                        selected: _statusFilter == null,
                        onTap: () => setState(() => _statusFilter = null),
                      ),
                      ...OrderStatus.values.map(
                        (s) => _StatusChip(
                          label: s.label,
                          selected: _statusFilter == s,
                          onTap: () => setState(() => _statusFilter = s),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: provider.isLoading && provider.orders.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : filtered.isEmpty
                      ? const Center(
                          child: Text(
                            'No orders found',
                            style: TextStyle(color: ShopColors.textSecondary),
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.fromLTRB(
                            16,
                            0,
                            16,
                            16 + bottomPadding,
                          ),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final order = filtered[index];
                            return _OrderCard(
                              order: order,
                              index: index + 1,
                              scheduledView:
                                  _showScheduled && _statusFilter == null,
                              showDeliveryDates:
                                  _statusFilter != null ||
                                  !_showScheduled ||
                                  order.status == OrderStatus.rejected ||
                                  order.status == OrderStatus.cancelled,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ShopOrderDetailScreen(order: order),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ToggleTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ToggleTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF5C5650) : Colors.transparent,
            borderRadius: BorderRadius.circular(26),
            border: selected
                ? Border.all(
                    color: Colors.white.withValues(alpha: 0.85),
                    width: 1,
                  )
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterBtn extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FilterBtn({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: ShopColors.chipUnselected,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: ShopColors.textSecondary),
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
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _StatusChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? ShopColors.surface : ShopColors.chipUnselected,
              borderRadius: BorderRadius.circular(20),
              border: selected
                  ? Border.all(color: ShopColors.textPrimary, width: 1.5)
                  : null,
            ),
            child: Text(
              label,
              style: TextStyle(
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 13,
                color: ShopColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderEntity order;
  final int index;
  final bool scheduledView;
  final bool showDeliveryDates;
  final VoidCallback onTap;

  const _OrderCard({
    required this.order,
    required this.index,
    required this.scheduledView,
    required this.showDeliveryDates,
    required this.onTap,
  });

  DateTime get _deliveryDate => order.createdAt.add(const Duration(days: 8));

  @override
  Widget build(BuildContext context) {
    final badge = _statusBadge(order.status);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: ShopDecorations.card,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          '$index. ${order.orderId}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: badge.$1,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: badge.$2, width: 0.8),
                        ),
                        child: Text(
                          _statusLabel(order.status),
                          style: TextStyle(
                            fontSize: 11,
                            color: badge.$2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${order.items.length} Items',
                    style: const TextStyle(
                      color: ShopColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  if (showDeliveryDates) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Ordered Date : ${DateFormatter.formatDateTime(order.createdAt)}',
                      style: const TextStyle(
                        color: ShopColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      'Delivery Date : ${DateFormatter.formatDateTime(_deliveryDate)}',
                      style: const TextStyle(
                        color: ShopColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ] else
                    Text(
                      DateFormatter.formatDateTime(order.createdAt),
                      style: const TextStyle(
                        color: ShopColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Icon(Icons.chevron_right, color: ShopColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:
        return 'Ordered';
      case OrderStatus.approved:
        return scheduledView ? 'Completed' : 'Approved';
      case OrderStatus.rejected:
        return 'Rejected';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  (Color, Color) _statusBadge(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:
        return (ShopColors.statusOrdered, ShopColors.statusOrderedText);
      case OrderStatus.approved:
        return scheduledView
            ? (ShopColors.statusCompleted, ShopColors.statusCompletedText)
            : (ShopColors.statusApproved, ShopColors.statusApprovedText);
      case OrderStatus.rejected:
        return (ShopColors.statusRejected, ShopColors.statusRejectedText);
      case OrderStatus.cancelled:
        return (ShopColors.statusCancelled, ShopColors.statusCancelledText);
    }
  }
}
