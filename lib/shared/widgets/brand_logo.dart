import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.light = false,
    this.compact = false,
  });

  final bool light;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textColor = light ? Colors.white : AppColors.forest;
    final accentColor = light ? AppColors.terracottaLight : AppColors.terracotta;
    final badgeBg = light ? Colors.white.withValues(alpha: 0.14) : AppColors.forest;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compact ? 32 : 38,
          height: compact ? 32 : 38,
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(compact ? 10 : 12),
          ),
          child: Icon(
            Icons.eco_rounded,
            color: light ? Colors.white : AppColors.cream,
            size: compact ? 18 : 22,
          ),
        ),
        SizedBox(width: compact ? 8 : 10),
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: compact ? 18 : 22,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.6,
              color: textColor,
            ),
            children: [
              const TextSpan(text: 'Vibe'),
              TextSpan(text: '&', style: TextStyle(color: accentColor)),
              const TextSpan(text: 'Thrive'),
            ],
          ),
        ),
      ],
    );
  }
}
