import 'package:flutter/material.dart';
import 'package:smartsplit_app/core/theme/app_colors.dart';
import 'package:smartsplit_app/core/theme/app_spacing.dart';

@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.cardElevation,
    required this.sectionSpacing,
    required this.positiveColor,
    required this.negativeColor,
  });

  final double cardElevation;
  final double sectionSpacing;
  final Color positiveColor;
  final Color negativeColor;

  static const light = AppThemeExtension(
    cardElevation: 2,
    sectionSpacing: AppSpacing.lg,
    positiveColor: AppColors.success,
    negativeColor: AppColors.error,
  );

  static const dark = AppThemeExtension(
    cardElevation: 1,
    sectionSpacing: AppSpacing.lg,
    positiveColor: AppColors.success,
    negativeColor: AppColors.error,
  );

  @override
  AppThemeExtension copyWith({
    double? cardElevation,
    double? sectionSpacing,
    Color? positiveColor,
    Color? negativeColor,
  }) {
    return AppThemeExtension(
      cardElevation: cardElevation ?? this.cardElevation,
      sectionSpacing: sectionSpacing ?? this.sectionSpacing,
      positiveColor: positiveColor ?? this.positiveColor,
      negativeColor: negativeColor ?? this.negativeColor,
    );
  }

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) return this;
    return AppThemeExtension(
      cardElevation: cardElevation + (other.cardElevation - cardElevation) * t,
      sectionSpacing:
          sectionSpacing + (other.sectionSpacing - sectionSpacing) * t,
      positiveColor: Color.lerp(positiveColor, other.positiveColor, t)!,
      negativeColor: Color.lerp(negativeColor, other.negativeColor, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppThemeExtension get appTheme =>
      Theme.of(this).extension<AppThemeExtension>() ?? AppThemeExtension.light;
}
