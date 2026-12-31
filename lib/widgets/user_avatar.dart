import 'dart:io';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class UserAvatar extends StatelessWidget {
  final Student? student;
  final String? overrideImagePath;
  final String fallbackName;
  final double radius;
  final bool showBorder;

  const UserAvatar({
    super.key,
    required this.student,
    this.overrideImagePath,
    this.fallbackName = '?',
    this.radius = 28,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = student?.color ?? AppColors.primaryLight;
    final initials = student?.initials ??
        (fallbackName.isNotEmpty ? fallbackName[0].toUpperCase() : '?');

    final path = overrideImagePath ?? student?.profileImagePath;
    final hasValidFile =
        path != null && path.trim().isNotEmpty && File(path).existsSync();

    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: bgColor,
      backgroundImage: hasValidFile ? FileImage(File(path)) : null,
      child: hasValidFile
          ? null
          : Text(
              initials,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: radius * 0.66,
                letterSpacing: 0.4,
              ),
            ),
    );

    if (!showBorder) return avatar;

    return Container(
      padding: const EdgeInsets.all(2.2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            bgColor.withAlpha(200),
            AppColors.accent.withAlpha(180),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(1.5),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: avatar,
      ),
    );
  }
}
