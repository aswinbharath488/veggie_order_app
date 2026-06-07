import 'package:flutter/material.dart';

class ShopColors {
  static const Color primary = Color(0xFF4A69FF);
  static const Color primaryDark = Color(0xFF3A54CC);
  static const Color headerBlue = Color(0xFF4A69FF);
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF8E8E8E);
  static const Color border = Color(0xFFE0E0E0);
  static const Color bannerYellow = Color(0xFFFFF8E1);
  static const Color bannerYellowText = Color(0xFF8D6E00);
  static const Color bannerGreen = Color(0xFFE8F5E9);
  static const Color bannerGreenText = Color(0xFF2E7D32);
  static const Color outOfStock = Color(0xFF707070);
  static const Color summaryBlue = Color(0xFFE8EAF6);
  static const Color orderIdBlue = Color(0xFF4A69FF);
  static const Color danger = Color(0xFFE53935);
  static const Color darkToggle = Color(0xFF2D2926);
  static const Color statusOrdered = Color(0xFFFFF3E0);
  static const Color statusOrderedText = Color(0xFFE65100);
  static const Color statusCompleted = Color(0xFFE8F5E9);
  static const Color statusCompletedText = Color(0xFF2E7D32);
  static const Color statusApproved = Color(0xFFE3F2FD);
  static const Color statusApprovedText = Color(0xFF1565C0);
  static const Color statusRejected = Color(0xFFFFF3E0);
  static const Color statusRejectedText = Color(0xFFEF6C00);
  static const Color statusCancelled = Color(0xFFFFEBEE);
  static const Color statusCancelledText = Color(0xFFC62828);
  static const Color statusPending = Color(0xFFFFF8E1);
  static const Color statusPendingText = Color(0xFFF57F17);
  static const Color profileGradientStart = Color(0xFF5D7CFF);
  static const Color profileGradientEnd = Color(0xFF1A2B6B);
  static const Color infoCardBg = Color(0xFFF8F9FB);
  static const Color chipUnselected = Color(0xFFF0F0F0);
  static const Color iconPurple = Color(0xFF7C4DFF);
  static const Color iconPurpleBg = Color(0xFFEDE7F6);
  static const Color iconGreen = Color(0xFF43A047);
  static const Color iconGreenBg = Color(0xFFE8F5E9);
  static const Color iconBlueBg = Color(0xFFE3F2FD);
  static const Color logoutBg = Color(0xFFFFEBEE);
}

class ShopDecorations {
  static BoxDecoration card = BoxDecoration(
    color: ShopColors.surface,
    borderRadius: BorderRadius.circular(14),
    boxShadow: const [
      BoxShadow(color: Color(0x0D000000), blurRadius: 6, offset: Offset(0, 2)),
    ],
  );

  static InputDecoration input(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: ShopColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      prefixIcon: const Icon(Icons.search, color: ShopColors.textSecondary),
    );
  }
}
