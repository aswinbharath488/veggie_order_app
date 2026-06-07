import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/store_assets.dart';

import '../../../../core/theme/store_theme.dart';

import '../../../../core/widgets/store_asset_icon.dart';

class StoreHeader extends StatelessWidget {
  final String title;

  final String subtitle;

  final VoidCallback? onMenuTap;

  final VoidCallback? onProfileTap;

  final bool showActions;

  const StoreHeader({
    super.key,

    this.title = AppConstants.brandName,

    this.subtitle = AppConstants.brandTagline,

    this.onMenuTap,

    this.onProfileTap,

    this.showActions = true,
  });

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _CurvedBottomClipper(),

      child: Container(
        width: double.infinity,

        color: StoreColors.darkHeader,

        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 12,

          left: 20,

          right: 20,

          bottom: 32,
        ),

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    title,

                    style: const TextStyle(
                      color: Colors.white,

                      fontSize: 22,

                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    subtitle,

                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),

                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            if (showActions) ...[
              _HeaderIconButton(asset: StoreAssets.menu, onTap: onMenuTap),

              const SizedBox(width: 8),

              _HeaderIconButton(
                asset: StoreAssets.profile,

                onTap: onProfileTap,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class StoreAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  final VoidCallback? onBack;

  const StoreAppBar({super.key, required this.title, this.onBack});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: StoreColors.surface,

      foregroundColor: StoreColors.textPrimary,

      elevation: 0,

      centerTitle: true,

      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, size: 20),

        onPressed: onBack ?? () => Navigator.pop(context),
      ),

      title: Text(
        title,

        style: const TextStyle(
          fontWeight: FontWeight.bold,

          fontSize: 18,

          color: StoreColors.textPrimary,
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final String asset;

  final VoidCallback? onTap;

  const _HeaderIconButton({required this.asset, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        width: 40,

        height: 40,

        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),

          shape: BoxShape.circle,
        ),

        child: Center(
          child: StoreAssetIcon(asset: asset, size: 20, color: Colors.white),
        ),
      ),
    );
  }
}

class _CurvedBottomClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.lineTo(0, size.height - 20);

    path.quadraticBezierTo(
      size.width / 2,

      size.height + 10,

      size.width,

      size.height - 20,
    );

    path.lineTo(size.width, 0);

    path.close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
