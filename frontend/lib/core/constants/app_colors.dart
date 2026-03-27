import 'package:flutter/material.dart';

/// Enterprise-grade design system color palette
class AppColors {
  AppColors._();

  // ─── Brand ───────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFFFF6D00);        // Energetic Orange
  static const Color primaryDark = Color(0xFFE65100);
  static const Color primaryLight = Color(0xFFFFAB40);
  static const Color accent = Color(0xFF00B0FF);         // Electric Blue
  static const Color accentAlt = Color(0xFF00E676);      // Vivid Green

  // ─── Background ──────────────────────────────────────────────────────────
  static const Color bgDark = Color(0xFF080C10);
  static const Color bgCard = Color(0xFF111820);
  static const Color bgCardElevated = Color(0xFF1A2233);
  static const Color bgSurface = Color(0xFF0D1117);
  static const Color bgInput = Color(0xFF1C2535);

  // ─── Text ────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFF0F6FF);
  static const Color textSecondary = Color(0xFF8899AA);
  static const Color textDisabled = Color(0xFF445566);
  static const Color textInverse = Color(0xFF080C10);

  // ─── Semantic ────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF00E676);
  static const Color warning = Color(0xFFFFAB00);
  static const Color error = Color(0xFFFF1744);
  static const Color info = Color(0xFF00B0FF);

  // ─── Borders ─────────────────────────────────────────────────────────────
  static const Color border = Color(0xFF1E2D3D);
  static const Color borderHighlight = Color(0xFF00E676);

  // ─── Gradients ───────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF00E676), Color(0xFF00B0FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF080C10), Color(0xFF0D1B2A), Color(0xFF00150E)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF111820), Color(0xFF1A2233)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const RadialGradient glowGreen = RadialGradient(
    colors: [Color(0x5500E676), Colors.transparent],
    radius: 0.8,
  );

  // ─── Overlay ─────────────────────────────────────────────────────────────
  static const Color overlay = Color(0x80000000);
  static const Color overlayLight = Color(0x40000000);
  static const Color shimmerBase = Color(0xFF1A2233);
  static const Color shimmerHighlight = Color(0xFF2A3A50);

  // ─── Status chip colors ──────────────────────────────────────────────────
  static const Color statusConfirmed = Color(0xFF00E676);
  static const Color statusPending = Color(0xFFFFAB00);
  static const Color statusCancelled = Color(0xFFFF1744);
  static const Color statusCompleted = Color(0xFF00B0FF);
}
