import 'package:flutter/material.dart';

/// Design system color tokens from Phase 4.1 (`01_figma_specifications.md`).
///
/// Palette mood: quiet white space + deep Ink Black (`#0B1220`) primary actions,
/// with Electric Sky (`#0EA5E9`) used sparingly as a single spark of energy.
class AppColors {
  const AppColors._();

  // Neutrals & Surfaces
  static const Color canvas = Color(0xFFFAFAFA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color inputFill = Color(0xFFF5F6F8);
  static const Color border = Color(0xFFE5E7EB);
  static const Color hairline = Color(0xFFF0F1F3);

  // Ink & Text Hierarchy (all >= 4.5:1 WCAG AA on white)
  static const Color ink = Color(0xFF0B1220);
  static const Color inkHover = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF4B5563);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color textDisabled = Color(0xFF9CA3AF);

  // Brand Accent (Electric Sky)
  static const Color accentSky = Color(0xFF0EA5E9);
  static const Color accentLink = Color(0xFF0369A1);
  static const Color accentTint = Color(0xFFF0F9FF);

  // Semantic Soft Tints (always soft background + high-contrast dark text)
  static const Color matchBg = Color(0xFFECFDF5);
  static const Color matchText = Color(0xFF047857);
  static const Color matchRingHigh = Color(0xFF10B981);

  static const Color gapBg = Color(0xFFFFF1F2);
  static const Color gapText = Color(0xFFBE123C);
  static const Color gapBorder = Color(0xFFFECDD3);

  static const Color reviewBg = Color(0xFFFFFBEB);
  static const Color reviewText = Color(0xFFB45309);

  static const Color neutralBg = Color(0xFFF1F5F9);
  static const Color neutralText = Color(0xFF475569);
}

/// Shape & radius tokens from Phase 4.1.
class AppRadii {
  const AppRadii._();

  static const double control = 14.0; // Buttons, text inputs
  static const double card = 20.0; // Job cards, bento cards
  static const double sheet = 28.0; // Bottom sheets, hero containers
  static const double pill = 9999.0; // Chips, status pills, floating nav
}
