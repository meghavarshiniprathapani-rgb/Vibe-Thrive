import 'package:flutter/material.dart';

/// Vibe&Thrive Brand Palette:
/// Deep forest green + warm terracotta + cream.
abstract final class AppColors {
  // Brand Primaries
  static const Color forest = Color(0xFF143A2E);
  static const Color forestLight = Color(0xFF1F5140);
  static const Color forestMuted = Color(0xFFE7EFEA);
  static const Color forestDeep = Color(0xFF0E2920);

  // Warm Accents
  static const Color terracotta = Color(0xFFC85A32);
  static const Color terracottaLight = Color(0xFFE87D55);
  static const Color terracottaMuted = Color(0xFFFAECE6);

  // Warm Neutrals / Surfaces
  static const Color cream = Color(0xFFFBF8F3);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color oat = Color(0xFFF2EDE4);
  static const Color oatDark = Color(0xFFE5DEC9);
  static const Color border = Color(0xFFEAE3D7);

  // Typography Ink
  static const Color ink = Color(0xFF1A231F);
  static const Color inkSecondary = Color(0xFF5A6560);
  static const Color inkTertiary = Color(0xFF8A948F);

  // Semantic & FSSAI Indicators
  static const Color veg = Color(0xFF1E7E48);
  static const Color nonVeg = Color(0xFFB5372B);
  static const Color vegan = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFB9770E);
  static const Color warningBg = Color(0xFFFDF3E1);
  static const Color success = Color(0xFF1A6B4A);
  static const Color successBg = Color(0xFFE6F3EC);
  static const Color info = Color(0xFF2C5E8A);
  static const Color infoBg = Color(0xFFE9F1F8);
}
