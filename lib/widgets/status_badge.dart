import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    Color color = AppColors.orange;
    Color bg = AppColors.orangeLight;
    if (status == 'Accepted') {
      color = AppColors.green;
      bg = AppColors.greenLight;
    } else if (status == 'Rejected') {
      color = AppColors.red;
      bg = AppColors.redLight;
    } else if (status == 'Completed') {
      color = AppColors.blue;
      bg = AppColors.blueLight;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
