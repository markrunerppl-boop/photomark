import 'package:material_ui/material_ui.dart';

/// ระบบสีและธีมโทนขาว–ชมพูพาสเทล มินิมอลสไตล์ Meitu
abstract final class AppColors {
  static const Color background = Color(0xFFFFF9FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color softPink = Color(0xFFFFF0F5);
  static const Color softPinkBorder = Color(0xFFFFDCE8);
  static const Color primaryPink = Color(0xFFFF7AA2);
  static const Color primaryPinkDark = Color(0xFFE85C87);
  static const Color secondaryPink = Color(0xFFFFB3C9);
  static const Color textPrimary = Color(0xFF2D232E);
  static const Color textSecondary = Color(0xFF8C7A84);
  static const Color canvasBackdrop = Color(0xFFFDF2F6);
}

abstract final class AppTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryPink,
      brightness: Brightness.light,
      primary: AppColors.primaryPink,
      onPrimary: Colors.white,
      secondary: AppColors.secondaryPink,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.primaryPink,
        inactiveTrackColor: AppColors.softPinkBorder,
        thumbColor: AppColors.primaryPink,
        overlayColor: AppColors.primaryPink.withValues(alpha: 0.16),
        trackHeight: 3.5,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryPink,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryPinkDark,
          side: const BorderSide(color: AppColors.softPinkBorder),
          backgroundColor: AppColors.softPink,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
