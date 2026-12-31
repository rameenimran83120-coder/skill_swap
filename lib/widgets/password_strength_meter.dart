import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Rules a strong password must satisfy.
class PasswordRules {
  static const minLength = 8;

  static bool hasLength(String p) => p.length >= minLength;
  static bool hasUpper(String p) => RegExp(r'[A-Z]').hasMatch(p);
  static bool hasLower(String p) => RegExp(r'[a-z]').hasMatch(p);
  static bool hasDigit(String p) => RegExp(r'[0-9]').hasMatch(p);
  static bool hasSpecial(String p) => RegExp(r'[^A-Za-z0-9]').hasMatch(p);

  /// Number of rules passed (0-5).
  static int score(String p) => [
        hasLength(p),
        hasUpper(p),
        hasLower(p),
        hasDigit(p),
        hasSpecial(p),
      ].where((ok) => ok).length;

  static bool isStrong(String p) => score(p) == 5;

  /// Form validator that explains what is still missing.
  static String? validate(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (!hasLength(v)) return 'Use at least $minLength characters';
    if (!hasUpper(v)) return 'Add at least one uppercase letter';
    if (!hasLower(v)) return 'Add at least one lowercase letter';
    if (!hasDigit(v)) return 'Add at least one number';
    if (!hasSpecial(v)) return 'Add at least one special character (e.g. @ # !)';
    return null;
  }
}

/// Live strength bar and checklist shown under the password field.
class PasswordStrengthMeter extends StatelessWidget {
  final String password;
  const PasswordStrengthMeter({super.key, required this.password});

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();

    final score = PasswordRules.score(password);
    late final String label;
    late final Color color;
    if (score <= 2) {
      label = 'Weak';
      color = AppColors.red;
    } else if (score <= 4) {
      label = 'Medium';
      color = AppColors.orange;
    } else {
      label = 'Strong';
      color = AppColors.green;
    }

    Widget rule(String text, bool ok) => Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              Icon(
                ok ? Icons.check_circle_rounded : Icons.circle_outlined,
                size: 14,
                color: ok ? AppColors.green : AppColors.textGrey,
              ),
              const SizedBox(width: 6),
              Text(
                text,
                style: TextStyle(
                  fontSize: 12,
                  color: ok ? AppColors.textBody : AppColors.textGrey,
                ),
              ),
            ],
          ),
        );

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: score / 5,
                    minHeight: 5,
                    backgroundColor: AppColors.border,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          rule('At least ${PasswordRules.minLength} characters',
              PasswordRules.hasLength(password)),
          rule('Uppercase letter (A-Z)', PasswordRules.hasUpper(password)),
          rule('Lowercase letter (a-z)', PasswordRules.hasLower(password)),
          rule('Number (0-9)', PasswordRules.hasDigit(password)),
          rule('Special character (e.g. @ # !)',
              PasswordRules.hasSpecial(password)),
        ],
      ),
    );
  }
}
