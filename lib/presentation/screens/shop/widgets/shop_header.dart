import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/shop_assets.dart';
import '../../../../core/theme/shop_theme.dart';

class ShopHeader extends StatelessWidget {
  final int cartCount;
  final VoidCallback? onCartTap;
  final VoidCallback? onProfileTap;

  const ShopHeader({
    super.key,
    this.cartCount = 0,
    this.onCartTap,
    this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _CurvedClipper(),
      child: Container(
        color: ShopColors.headerBlue,
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 8,
          left: 20,
          right: 16,
          bottom: 28,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    AppConstants.brandName,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    AppConstants.brandTagline,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            _AssetIconBtn(
              asset: ShopAssets.cart,
              badge: cartCount > 0 ? cartCount : null,
              onTap: onCartTap,
            ),
            const SizedBox(width: 8),
            _AssetIconBtn(asset: ShopAssets.profile, onTap: onProfileTap),
          ],
        ),
      ),
    );
  }
}

class ShopAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool blueStyle;

  const ShopAppBar({super.key, required this.title, this.blueStyle = false});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final fg = blueStyle ? Colors.white : ShopColors.textPrimary;
    final bg = blueStyle ? ShopColors.primary : ShopColors.surface;

    return AppBar(
      backgroundColor: bg,
      foregroundColor: fg,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios, size: 20, color: fg),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: fg),
      ),
    );
  }
}

class _AssetIconBtn extends StatelessWidget {
  final String asset;
  final int? badge;
  final VoidCallback? onTap;

  const _AssetIconBtn({required this.asset, this.badge, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Padding(
              padding: const EdgeInsets.all(9),
              child: Image.asset(asset, fit: BoxFit.contain),
            ),
          ),
          if (badge != null)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: ShopColors.danger,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$badge',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CurvedClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 16);
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 8,
      size.width,
      size.height - 16,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
