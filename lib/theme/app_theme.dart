import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Luxury "Espresso Bronze & Gold" professional palette with a refined, flat-and-soft design language.
/// All color names are unchanged so every screen/widget picks up the new look.
class AppColors {
  // Brand
  static const primary = Color(0xFF4A2E1B);       // Espresso Brown
  static const primaryMid = Color(0xFF6B4423);    // Rich Walnut
  static const primaryLight = Color(0xFF8A5A2B);  // Signature Bronze (main action color)
  static const accent = Color(0xFFD4A017);        // Antique Gold
  static const navy = Color(0xFF1A0F08);          // Carbon Black
  static const slate = Color(0xFF2B1F16);         // Slate

  // Surfaces
  static const background = Color(0xFFFAF6F0);    // Cool Light Canvas
  static const surface = Colors.white;
  static const surfaceAlt = Color(0xFFFCFAF6);
  static const cardTint = Color(0xFFF5EBDD);      // Soft Cream Tint

  // Status colors
  static const green = Color(0xFF15803D);
  static const greenLight = Color(0xFFDCF3E3);
  static const orange = Color(0xFFB45309);
  static const orangeLight = Color(0xFFFBEBD0);
  static const red = Color(0xFFC62828);
  static const redLight = Color(0xFFFDE4E4);
  static const blue = Color(0xFF2563EB);
  static const blueLight = Color(0xFFDEE8FF);

  // Text & borders
  static const textDark = Color(0xFF1F140C);
  static const textBody = Color(0xFF4A3D32);
  static const textGrey = Color(0xFF80725F);
  static const border = Color(0xFFE9DFD0);
}

class AppShadows {
  // Layered, brown-tinted shadows: a tight contact shadow + a wide soft glow.
  static List<BoxShadow> get card => [
        BoxShadow(
          color: const Color(0xFF4A2E1B).withAlpha(10),
          blurRadius: 3,
          offset: const Offset(0, 1),
        ),
        BoxShadow(
          color: const Color(0xFF4A2E1B).withAlpha(14),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> get soft => [
        BoxShadow(
          color: const Color(0xFF4A2E1B).withAlpha(40),
          blurRadius: 28,
          offset: const Offset(0, 14),
        ),
      ];
}

class AppTheme {
  static OutlineInputBorder _border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryLight,
          primary: AppColors.primaryLight,
          secondary: AppColors.accent,
          surface: AppColors.background,
        ),
        scaffoldBackgroundColor: AppColors.background,
        // Smooth, native-feeling page transitions on every platform.
        pageTransitionsTheme: const PageTransitionsTheme(builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        }),
        dividerTheme: const DividerThemeData(
          color: AppColors.border,
          thickness: 1,
          space: 1,
        ),
        // Bronze gradient app bar (gradient comes from AppBarGradient).
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          toolbarHeight: 64,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          iconTheme: IconThemeData(color: Colors.white),
          actionsIconTheme: IconThemeData(color: Colors.white),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
          ),
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: -0.2,
          ),
        ),
        // Crisp inputs: sharper corners, soft grey icon, bold bronze focus ring.
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          hintStyle: const TextStyle(color: AppColors.textGrey, fontSize: 14),
          prefixIconColor: AppColors.textGrey,
          border: _border(AppColors.border),
          enabledBorder: _border(AppColors.border),
          focusedBorder: _border(AppColors.primaryLight, width: 1.8),
          errorBorder: _border(AppColors.red),
          focusedErrorBorder: _border(AppColors.red, width: 1.8),
        ),
        // Bottom bar with a pill indicator and always-visible labels.
        navigationBarTheme: NavigationBarThemeData(
          height: 68,
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.cardTint,
          indicatorShape: const StadiumBorder(),
          surfaceTintColor: Colors.transparent,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? AppColors.primaryLight : AppColors.textGrey,
            );
          }),
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.slate,
          contentTextStyle:
              const TextStyle(color: Colors.white, fontSize: 13.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: AppColors.primaryLight,
        ),
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: AppColors.primaryLight,
          selectionColor: AppColors.primaryLight.withAlpha(60),
          selectionHandleColor: AppColors.primaryLight,
        ),
      );
}
