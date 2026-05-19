import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/colors.dart';

enum AppThemeMode {
  light,
  dark,
  system,
}

class ThemeProvider with ChangeNotifier {
  AppThemeMode _themeMode = AppThemeMode.light;
  Color _moodBasedColor = AppColors.moodCalm;
  String _currentMood = '';

  // Getters
  AppThemeMode get themeMode => _themeMode;
  Color get moodBasedColor => _moodBasedColor;
  String get currentMood => _currentMood;
  bool get isDarkMode => _themeMode == AppThemeMode.dark;

  ThemeProvider() {
    _loadThemePreference();
  }

  // ============ LOAD THEME PREFERENCE ============
  Future<void> _loadThemePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeModeString = prefs.getString('themeMode') ?? 'light';

      switch (themeModeString) {
        case 'dark':
          _themeMode = AppThemeMode.dark;
          break;
        case 'system':
          _themeMode = AppThemeMode.system;
          break;
        default:
          _themeMode = AppThemeMode.light;
      }

      notifyListeners();
    } catch (e) {
      // Default to light theme
    }
  }

  // ============ SAVE THEME PREFERENCE ============
  Future<void> _saveThemePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String themeModeString;

      switch (_themeMode) {
        case AppThemeMode.dark:
          themeModeString = 'dark';
          break;
        case AppThemeMode.system:
          themeModeString = 'system';
          break;
        default:
          themeModeString = 'light';
      }

      await prefs.setString('themeMode', themeModeString);
    } catch (e) {
      // Silent fail
    }
  }

  // ============ SET THEME MODE ============
  void setThemeMode(AppThemeMode mode) {
    _themeMode = mode;
    _saveThemePreference();
    notifyListeners();
  }

  // ============ TOGGLE THEME ============
  void toggleTheme() {
    if (_themeMode == AppThemeMode.light) {
      _themeMode = AppThemeMode.dark;
    } else {
      _themeMode = AppThemeMode.light;
    }

    _saveThemePreference();
    notifyListeners();
  }

  // ============ UPDATE MOOD BASED COLOR ============
  void updateMoodColor(String mood) {
    _currentMood = mood;
    _moodBasedColor = AppColors.getMoodColor(mood);
    notifyListeners();
  }

  // ============ UPDATE COMMUNITY MOOD ============
  void updateCommunityMood(List<String> recentMoods) {
    if (recentMoods.isEmpty) {
      _moodBasedColor = AppColors.moodCalm;
      return;
    }

    // Count mood frequencies
    final moodCount = <String, int>{};
    for (var mood in recentMoods) {
      moodCount[mood] = (moodCount[mood] ?? 0) + 1;
    }

    // Find most common mood
    String dominantMood = recentMoods.first;
    int maxCount = 0;

    moodCount.forEach((mood, count) {
      if (count > maxCount) {
        maxCount = count;
        dominantMood = mood;
      }
    });

    _currentMood = dominantMood;
    _moodBasedColor = AppColors.getMoodColor(dominantMood);
    notifyListeners();
  }

  // ============ GET LIGHT THEME ============
  ThemeData getLightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.primaryLime,
      scaffoldBackgroundColor: AppColors.primaryWhite,
      colorScheme: ColorScheme.light(
        primary: AppColors.primaryLime,
        secondary: AppColors.limeLight,
        surface: AppColors.primaryWhite,
        error: AppColors.error,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primaryWhite,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.black),
        titleTextStyle: TextStyle(
          color: AppColors.black,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ============ GET DARK THEME ============
  ThemeData getDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: AppColors.primaryLime,
      scaffoldBackgroundColor: AppColors.grey900,
      colorScheme: ColorScheme.dark(
        primary: AppColors.primaryLime,
        secondary: AppColors.limeLight,
        surface: AppColors.grey800,
        error: AppColors.error,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.grey900,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.primaryWhite),
        titleTextStyle: const TextStyle(
          color: AppColors.primaryWhite,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}