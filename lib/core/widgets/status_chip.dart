import 'package:flutter/material.dart';
import '../constants/app_enums.dart';
import '../theme/app_theme.dart';

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const StatusChip({super.key, required this.label, required this.color});

  factory StatusChip.order(OrderStatus status) {
    Color color;
    switch (status) {
      case OrderStatus.pending:
        color = AppColors.warning;
      case OrderStatus.approved:
        color = AppColors.success;
      case OrderStatus.rejected:
        color = AppColors.error;
      case OrderStatus.cancelled:
        color = AppColors.textSecondary;
    }
    return StatusChip(label: status.label, color: color);
  }

  factory StatusChip.vegetable(VegetableStatus status) {
    return StatusChip(
      label: status.label,
      color: status == VegetableStatus.available
          ? AppColors.success
          : AppColors.error,
    );
  }

  factory StatusChip.shop(ShopStatus status) {
    return StatusChip(
      label: status.label,
      color: status == ShopStatus.active ? AppColors.success : AppColors.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
