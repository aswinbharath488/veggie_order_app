import 'package:flutter/material.dart';

class StoreColors {
  static const Color dark = Color(0xFF2D2926);
  static const Color darkHeader = Color(0xFF1F1F1F);
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF8E8E8E);
  static const Color border = Color(0xFFE0E0E0);
  static const Color scheduled = Color(0xFFE67E22);
  static const Color orderOrange = Color(0xFFF39C12);
  static const Color completed = Color(0xFF27AE60);
  static const Color activeGreen = Color(0xFFE8F5E9);
  static const Color activeGreenText = Color(0xFF2E7D32);
  static const Color inactiveRed = Color(0xFFFFEBEE);
  static const Color inactiveRedText = Color(0xFFD32F2F);
  static const Color chipSelected = Color(0xFF2D2926);
  static const Color filterBg = Color(0xFFF2F2F2);
  static const Color totalOrdersBlue = Color(0xFFD1EEFC);
  static const Color completeOrdersGreen = Color(0xFFC7F9D3);
  static const Color linkBlue = Color(0xFF2196F3);
  static const Color danger = Color(0xFFE53935);
}

class StoreDecorations {
  static BoxDecoration card = BoxDecoration(
    color: StoreColors.surface,
    borderRadius: BorderRadius.circular(16),
    boxShadow: const [
      BoxShadow(color: Color(0x0D000000), blurRadius: 8, offset: Offset(0, 2)),
    ],
  );

  static BoxDecoration darkButton = BoxDecoration(
    color: StoreColors.dark,
    borderRadius: BorderRadius.circular(28),
  );

  static InputDecoration inputDecoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: StoreColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: StoreColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: StoreColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: StoreColors.dark, width: 1.5),
      ),
      labelStyle: const TextStyle(
        color: StoreColors.textSecondary,
        fontSize: 13,
      ),
      hintStyle: const TextStyle(color: StoreColors.textSecondary),
    );
  }
}
