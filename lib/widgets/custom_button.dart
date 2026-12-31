import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool outlined;
  final IconData? icon;
  final Color? color;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.outlined = false,
    this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.primaryLight;
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    final label = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
        Text(
          text,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ],
    );

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: outlined
          ? OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: activeColor,
                backgroundColor: AppColors.surface,
                side: BorderSide(color: activeColor, width: 1.4),
                shape: shape,
              ),
              child: label,
            )
          : DecoratedBox(
              decoration: BoxDecoration(
                gradient: color == null
                    ? const LinearGradient(
                        colors: [AppColors.primaryMid, AppColors.primaryLight],
                      )
                    : null,
                color: color,
                borderRadius: BorderRadius.circular(14),
                boxShadow: onPressed == null
                    ? null
                    : [
                        BoxShadow(
                          color: activeColor.withAlpha(90),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
              ),
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: AppColors.border,
                  foregroundColor: Colors.white,
                  shadowColor: Colors.transparent,
                  elevation: 0,
                  shape: shape,
                ),
                child: label,
              ),
            ),
    );
  }
}
