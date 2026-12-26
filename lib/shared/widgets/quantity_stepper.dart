import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
    this.compact = false,
  });

  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final height = compact ? 32.0 : 36.0;
    if (quantity <= 0) {
      return SizedBox(
        height: height,
        child: OutlinedButton(
          onPressed: onAdd,
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.forest,
            side: const BorderSide(color: AppColors.forest, width: 1.2),
            padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            'ADD',
            style: TextStyle(
              fontSize: compact ? 12 : 12.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
        ),
      );
    }

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.forest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            icon: Icons.remove_rounded,
            onTap: onRemove,
            size: height,
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 4 : 6),
            child: Text(
              '$quantity',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: compact ? 12.5 : 13.5,
              ),
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            onTap: onAdd,
            size: height,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.onTap,
    required this.size,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: size * 0.85,
        height: size,
        child: Icon(icon, size: 16, color: Colors.white),
      ),
    );
  }
}
