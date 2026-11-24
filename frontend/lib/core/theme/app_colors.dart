import 'package:flutter/material.dart';

/// Semantic Color Palette untuk NexBill
/// Mengikuti spesifikasi docs/DESIGN_SYSTEM.md
class AppColors {
  // Brand & Primaries
  static const Color primary = Color(0xFF2563EB); // Royal Blue
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color primaryLight = Color(0xFFDBEAFE);

  // Surfaces & Backgrounds
  static const Color background = Color(0xFFF8FAFC); // Slate 50
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // Text & Content
  static const Color textPrimary = Color(0xFF0F172A); // Slate 900
  static const Color textSecondary = Color(0xFF64748B); // Slate 500
  static const Color textMuted = Color(0xFF94A3B8); // Slate 400

  // Financial Semantics
  static const Color income = Color(0xFF16A34A); // Emerald 600
  static const Color incomeBackground = Color(0xFFDCFCE7);
  static const Color expense = Color(0xFFDC2626); // Red 600
  static const Color expenseBackground = Color(0xFFFEE2E2);
  static const Color warning = Color(0xFFD97706); // Amber 600
  static const Color warningBackground = Color(0xFFFEF3C7);

  // Borders & Dividers
  static const Color border = Color(0xFFE2E8F0); // Slate 200
  static const Color divider = Color(0xFFF1F5F9); // Slate 100
}
