import 'package:flutter/material.dart';

/// Warna diambil dari mockup ParkirWoi.
class AppColors {
  AppColors._();

  static const background = Color(0xFFF5F6FB);
  static const surface = Colors.white;
  static const primary = Color(0xFF3535D0);
  static const primaryTint = Color(0xFFECEDFF);
  static const navy = Color(0xFF1F1F5C);
  static const navyTile = Color(0xFF33337A);
  static const lime = Color(0xFFD4F56A);
  static const ink = Color(0xFF171A3A);
  static const muted = Color(0xFF5B6180);
  static const border = Color(0xFFE3E5F0);
  static const success = Color(0xFF1F5A3F);
  static const successTint = Color(0xFFE6F2EA);
  static const danger = Color(0xFFC62E2E);
}

class AppText {
  AppText._();

  static const rowTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );
  static const rowSubtitle = TextStyle(
    fontSize: 14,
    color: AppColors.muted,
  );
  static const fieldLabel = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary)
          .copyWith(primary: AppColors.primary, onPrimary: Colors.white),
      scaffoldBackgroundColor: AppColors.background,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        space: 1,
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
