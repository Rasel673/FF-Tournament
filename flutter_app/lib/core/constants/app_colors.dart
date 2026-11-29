import 'package:flutter/material.dart';

class AppColors {
  // Brand Primary (Gaming Flame Orange / Amber)
  static const Color primary = Color(0xFFEA580C);
  static const Color primaryLight = Color(0xFFF97316);
  static const Color primaryDark = Color(0xFFC2410C);
  static const Color primaryAccent = Color(0xFFFF8A3D);

  // Secondary Accents
  static const Color secondary = Color(0xFF0EA5E9); // Sky / Cyan
  static const Color accentGold = Color(0xFFF59E0B); // Amber / Gold
  static const Color accentGreen = Color(0xFF10B981); // Emerald Winning
  static const Color accentPurple = Color(0xFF8B5CF6); // Purple Moderator
  static const Color accentCyan = Color(0xFF06B6D4); // Cyber Cyan

  // Dark Theme Background & Surfaces (Gaming Deep Black & Crisp Orange Borders)
  static const Color darkBackground = Color(0xFF070A0F);
  static const Color darkSurface = Color(0xFF0D121B);
  static const Color darkCard = Color(0xFF101622);
  static const Color darkCardElevated = Color(0xFF161E2E);
  static const Color darkBorder = Color(0xFFEA580C);
  static const Color cardOrangeBorder = Color(0xFFEA580C);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextMuted = Color(0xFF64748B);
  static const Color uidColor = Color(0xFF818CF8);

  // Light Theme Background & Surfaces
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextMuted = Color(0xFF94A3B8);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // Theme Aliases for Quick UI Access
  static const Color background = darkBackground;
  static const Color backgroundDark = darkBackground;
  static const Color surface = darkSurface;
  static const Color surfaceLight = darkCardElevated;
  static const Color card = darkCard;
  static const Color border = darkBorder;
  static const Color textPrimary = darkTextPrimary;
  static const Color textSecondary = darkTextSecondary;
  static const Color textMuted = darkTextMuted;
  static const Color gold = accentGold;
  static const Color danger = error;

  // Gradients
  static const LinearGradient flameGradient = LinearGradient(
    colors: [Color(0xFFEA580C), Color(0xFFF59E0B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1A2640), Color(0xFF131D31)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
