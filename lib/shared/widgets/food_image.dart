import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class FoodImage extends StatelessWidget {
  const FoodImage({
    super.key,
    required this.assetPath,
    this.width,
    this.height,
    this.borderRadius = BorderRadius.zero,
    this.fit = BoxFit.cover,
  });

  final String assetPath;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.asset(
        assetPath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => Container(
          width: width,
          height: height,
          color: AppColors.oat,
          alignment: Alignment.center,
          child: const Icon(
            Icons.restaurant_rounded,
            color: AppColors.inkTertiary,
            size: 28,
          ),
        ),
      ),
    );
  }
}
