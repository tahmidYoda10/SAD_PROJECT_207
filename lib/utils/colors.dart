import 'package:flutter/material.dart';

class AppColors {
  // Primary Brand Colors
  static const Color primaryWhite = Color(0xFFFFFFFF);
  static const Color primaryLime = Color(0xFF32CD32);
  static const Color limeLight = Color(0xFF7FE57F);
  static const Color limeDark = Color(0xFF228B22);
  static const Color limeAccent = Color(0xFFCCFF90);

  // Neutrals
  static const Color black = Color(0xFF0D0D0D);
  static const Color grey900 = Color(0xFF1A1A1A);
  static const Color grey800 = Color(0xFF2E2E2E);
  static const Color grey700 = Color(0xFF4A4A4A);
  static const Color grey600 = Color(0xFF6B6B6B);
  static const Color grey500 = Color(0xFF9E9E9E);
  static const Color grey400 = Color(0xFFBDBDBD);
  static const Color grey300 = Color(0xFFE0E0E0);
  static const Color grey200 = Color(0xFFEEEEEE);
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey50 = Color(0xFFFAFAFA);

  static const Color greyMedium = Color(0xFF9E9E9E);
  static const Color greyLight = Color(0xFFE0E0E0);

  // Mood-based Background Tints
  static const Color moodAngry = Color(0xFFFFF5F5);
  static const Color moodSad = Color(0xFFF0F8FF);
  static const Color moodAnxious = Color(0xFFFFFFF0);
  static const Color moodFrustrated = Color(0xFFFFF9E6);
  static const Color moodCalm = Color(0xFFF1F8F4);

  // Semantic Colors
  static const Color success = Color(0xFF32CD32);
  static const Color error = Color(0xFFFF4444);
  static const Color warning = Color(0xFFFFAA00);
  static const Color info = Color(0xFF2196F3);

  // Overlay & Shadows
  static const Color overlay = Color(0x80000000);
  static const Color overlayLight = Color(0x40000000);
  static const Color shadowLight = Color(0x1A000000);
  static const Color shadowMedium = Color(0x33000000);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryLime, limeLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient subtleGradient = LinearGradient(
    colors: [primaryWhite, grey50],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Get mood color based on mood key string
  static Color getMoodColor(String mood) {
    switch (mood) {
      case 'angry':
        return moodAngry;
      case 'sad':
        return moodSad;
      case 'anxious':
        return moodAnxious;
      case 'frustrated':
        return moodFrustrated;
      default:
        return moodCalm;
    }
  }

  // Get mood accent color
  static Color getMoodAccent(String mood) {
    switch (mood) {
      case 'angry':
        return const Color(0xFFFF6B6B);
      case 'sad':
        return const Color(0xFF4A90E2);
      case 'anxious':
        return const Color(0xFFFFA726);
      case 'frustrated':
        return const Color(0xFFE63946);
      default:
        return primaryLime;
    }
  }

  // Get mood icon color for display
  static Color getMoodIconColor(String mood) {
    switch (mood) {
      case 'angry':
        return const Color(0xFFFF6B6B);
      case 'sad':
        return const Color(0xFF4A90E2);
      case 'anxious':
        return const Color(0xFFFFA726);
      case 'frustrated':
        return const Color(0xFFE63946);
      default:
        return primaryLime;
    }
  }
}