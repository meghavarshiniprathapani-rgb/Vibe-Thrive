import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Authentic Indian FSSAI-style square-and-dot veg / non-veg indicator.
class VegBadge extends StatelessWidget {
  const VegBadge({
    super.key,
    required this.isVeg,
    this.size = 15,
  });

  final bool isVeg;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = isVeg ? AppColors.veg : AppColors.nonVeg;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: color, width: 1.4),
        borderRadius: BorderRadius.circular(3.5),
      ),
      alignment: Alignment.center,
      child: Container(
        width: size * 0.46,
        height: size * 0.46,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
