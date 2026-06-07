import 'package:flutter/material.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/theme/store_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/order_entity.dart';

class StoreOrderCard extends StatelessWidget {
  final OrderEntity order;
  final int? index;
  final VoidCallback? onTap;

  const StoreOrderCard({
    super.key,
    required this.order,
    this.index,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: StoreDecorations.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              index != null ? '$index. ${order.shopName}' : order.shopName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: StoreColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            ...order.items.asMap().entries.map((entry) {
              final i = entry.key + 1;
              final item = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$i ${item.vegetableName}',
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
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                _formatTimestamp(order.createdAt),
                style: const TextStyle(
                  fontSize: 12,
                  color: StoreColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime date) {
    final formatted = DateFormatter.formatDateTime(date);
    return formatted
        .replaceAll('AM', 'am')
        .replaceAll('PM', 'pm')
        .replaceAll(', ', ', ');
  }
}

class StoreStatCards extends StatelessWidget {
  final int scheduled;
  final int orders;
  final int completed;

  const StoreStatCards({
    super.key,
    required this.scheduled,
    required this.orders,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              label: 'Scheduled',
              count: scheduled,
              color: StoreColors.scheduled,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatCard(
              label: 'Order',
              count: orders,
              color: StoreColors.orderOrange,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatCard(
              label: 'Completed',
              count: completed,
              color: StoreColors.completed,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatCard({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$count',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class StoreDarkButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;

  const StoreDarkButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: StoreDecorations.darkButton,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
