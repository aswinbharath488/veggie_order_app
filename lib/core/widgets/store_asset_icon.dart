import 'package:flutter/material.dart';

class StoreAssetIcon extends StatelessWidget {
  final String asset;
  final double size;
  final Color? color;

  const StoreAssetIcon({
    super.key,
    required this.asset,
    this.size = 24,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );

    if (color == null) return image;

    return ColorFiltered(
      colorFilter: ColorFilter.mode(color!, BlendMode.srcIn),
      child: image,
    );
  }
}
