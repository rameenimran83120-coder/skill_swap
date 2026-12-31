import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SkillChip extends StatelessWidget {
  final String label;
  final bool isTeach;

  const SkillChip({super.key, required this.label, required this.isTeach});

  @override
  Widget build(BuildContext context) {
    final color = isTeach ? AppColors.green : AppColors.orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: isTeach ? AppColors.greenLight : AppColors.orangeLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isTeach ? Icons.check_circle_rounded : Icons.auto_awesome_rounded,
            size: 13,
            color: color,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
