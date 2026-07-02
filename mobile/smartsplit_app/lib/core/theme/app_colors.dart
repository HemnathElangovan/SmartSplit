import 'package:flutter/material.dart';

/// Brand and semantic colors used across the app.
abstract final class AppColors {
  static const primary = Color(0xFF2563EB);
  static const primaryDark = Color(0xFF1D4ED8);
  static const secondary = Color(0xFF7C3AED);
  static const success = Color(0xFF059669);
  static const warning = Color(0xFFF59E0B);
  static const error = Color(0xFFDC2626);
  static const info = Color(0xFF0891B2);

  static const oweGradient = [Color(0xFFEF4444), Color(0xFFF97316)];
  static const owedGradient = [Color(0xFF10B981), Color(0xFF059669)];
  static const balanceGradient = [Color(0xFF2563EB), Color(0xFF7C3AED)];
  static const spendingGradient = [Color(0xFF6366F1), Color(0xFF8B5CF6)];
}
