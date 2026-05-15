import 'package:flutter/material.dart';

abstract final class AppColors {
  static const brand = Color(0xFF16A34A);
  static const brandAccent = Color(0xFF22C55E);
  static const darkSurface = Color(0xFF0F172A);
  static const background = Color(0xFFF7F8FA);
  static const cardSurface = Color(0xFFFFFFFF);
  static const mutedSurface = Color(0xFFEEF2F6);
  static const primaryText = Color(0xFF0F172A);
  static const secondaryText = Color(0xFF64748B);
  static const success = Color(0xFF10B981);
  static const danger = Color(0xFFEF4444);
  static const warning = Color(0xFFF59E0B);
  
  static const brandDark = Color(0xFF15803D);
  static const brandSoft = Color(0xFFDCFCE7);
  static const mint = Color(0xFF10B981);
  static const amber = Color(0xFFF59E0B);
  static const sky = Color(0xFF0EA5E9);
  static const leaf = Color(0xFF16A34A);
  static const lime = Color(0xFF84CC16);
  static const canvas = Color(0xFFF8FAFC);
  
  // Legacy aliases for compatibility
  static const surface = cardSurface;
  static const surfaceSoft = mutedSurface;
  static const ink = primaryText;
  static const muted = secondaryText;
  static const coral = danger;
  static const peach = Color(0xFFFEE2E2);
  static const border = Color(0xFFE2E8F0);
  static const shadow = Color(0x140F172A);
  static const navy = Color(0xFF1E293B);

  // Gradients
  static const LinearGradient emeraldMint = LinearGradient(
    colors: [Color(0xFF059669), Color(0xFF34D399)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient navyIndigo = LinearGradient(
    colors: [Color(0xFF1E1B4B), Color(0xFF4338CA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient orangePeach = LinearGradient(
    colors: [Color(0xFFEA580C), Color(0xFFFDBA74)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient greenCyan = LinearGradient(
    colors: [Color(0xFF059669), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
