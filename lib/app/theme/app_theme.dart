import 'package:material_ui/material_ui.dart';

/// Jetons de couleur de l'application (thème sombre).
abstract final class AppColors {
  static const background = Color(0xFF080B12);
  static const surface = Color(0xFF101522);
  static const surfaceHigh = Color(0xFF171E2E);
  static const border = Color(0xFF222B3D);

  static const primary = Color(0xFF7C5CFF);
  static const primarySoft = Color(0xFFA594FF);
  static const accent = Color(0xFF33D6C4);

  static const textPrimary = Color(0xFFF2F5FB);
  static const textSecondary = Color(0xFF98A3BA);
  static const textMuted = Color(0xFF6E7A93);

  static const platinum = Color(0xFFE3E9F2);
  static const gold = Color(0xFFF2C14E);
  static const silver = Color(0xFFB4BFD0);
  static const bronze = Color(0xFFD08A5E);
  static const danger = Color(0xFFE5484D);
}

abstract final class AppTheme {
  static ThemeData get dark {
    final base = ThemeData(brightness: Brightness.dark);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.primary,
          onPrimary: Colors.white,
          secondary: AppColors.accent,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
          outline: AppColors.border,
        );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      splashFactory: InkSparkle.splashFactory,
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        indicatorColor: AppColors.primary.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.textPrimary : AppColors.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.primarySoft : AppColors.textSecondary,
          );
        }),
      ),
    );
  }
}
