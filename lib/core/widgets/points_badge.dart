import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class PointsBadge extends StatelessWidget {
  final int points;
  final double fontSize;
  final bool showSign;

  const PointsBadge({
    super.key,
    required this.points,
    this.fontSize = 14,
    this.showSign = true,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = points > 0;
    final color = isPositive ? AppColors.success : AppColors.error;
    final bgColor = isPositive ? AppColors.successLight : AppColors.errorLight;
    final sign = showSign ? (isPositive ? '+' : '') : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Text(
        '$sign$points',
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
