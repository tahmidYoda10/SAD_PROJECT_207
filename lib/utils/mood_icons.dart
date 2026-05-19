import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'colors.dart';
import 'constants.dart';

/// Centralized mood icon helper - no emojis, only Iconsax icons
class MoodIcons {
  // Get icon for mood key
  static IconData getIcon(String mood) {
    switch (mood) {
      case AppConstants.moodAngry:
        return Iconsax.activity; // rage/angry feel
      case AppConstants.moodSad:
        return Iconsax.heart_remove; // sad feel
      case AppConstants.moodAnxious:
        return Iconsax.warning_2; // anxious/worried
      case AppConstants.moodFrustrated:
        return Iconsax.dislike; // frustrated
      default:
        return Iconsax.happyemoji; // calm/default
    }
  }

  // Get label for mood key
  static String getLabel(String mood) {
    return AppConstants.moodLabels[mood] ?? mood;
  }

  // Get background color
  static Color getColor(String mood) {
    return AppColors.getMoodColor(mood);
  }

  // Get accent color
  static Color getAccent(String mood) {
    return AppColors.getMoodAccent(mood);
  }

  // Build mood icon widget
  static Widget buildMoodIcon({
    required String mood,
    double size = 24,
    bool showBackground = true,
  }) {
    final accent = getAccent(mood);
    final bg = getColor(mood);

    if (!showBackground) {
      return Icon(getIcon(mood), size: size, color: accent);
    }

    return Container(
      padding: EdgeInsets.all(size * 0.25),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.4),
      ),
      child: Icon(getIcon(mood), size: size, color: accent),
    );
  }
}