import 'package:flutter/material.dart';

class AppConstants {
  // ============ APP INFORMATION ============
  static const String appName = 'Shanti';
  static const String appNameBangla = 'শান্তি';
  static const String appTagline = 'মনের কথা বলুন, শান্তি পান';
  static const String appVersion = '1.0.0';

  // ============ CONTENT LIMITS ============
  static const int maxPostLength = 800;
  static const int minPostLength = 10;
  static const int maxUsernameLength = 20;
  static const int minUsernameLength = 3;
  static const int maxPasswordLength = 50;
  static const int minPasswordLength = 8;
  static const int maxCommentLength = 300;
  static const int minCommentLength = 1;

  // ============ TIME LIMITS ============
  static const int postEditTimeLimit = 300;
  static const int otpExpireTime = 300;
  static const int otpResendDelay = 60;

  // ============ ANIMATION DURATIONS ============
  static const int splashDuration = 2500;
  static const int kabootorAnimationDuration = 2000;
  static const int shimmerDuration = 1500;
  static const int pageTransitionDuration = 300;
  static const int buttonPressDuration = 100;
  static const int successMessageDuration = 200;

  // ============ GAME SETTINGS ============
  static const int bubblePopDuration = 30;
  static const int breathingInhaleDuration = 4;
  static const int breathingHoldDuration = 4;
  static const int breathingExhaleDuration = 4;
  static const int breathingRounds = 5;
  static const int stressSmashDuration = 60;

  // ============ PAGINATION ============
  static const int postsPerPage = 15;
  static const int commentsPerPage = 20;
  static const int notificationsPerPage = 30;

  // ============ SPACING ============
  static const double spaceXS = 4.0;
  static const double spaceS = 8.0;
  static const double spaceM = 12.0;
  static const double spaceL = 16.0;
  static const double spaceXL = 20.0;
  static const double space2XL = 24.0;
  static const double space3XL = 32.0;
  static const double space4XL = 40.0;
  static const double space5XL = 48.0;

  // ============ PADDING ============
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 12.0;
  static const double paddingL = 16.0;
  static const double paddingXL = 20.0;
  static const double padding2XL = 24.0;
  static const double padding3XL = 32.0;

  // ============ BORDER RADIUS ============
  static const double radiusXS = 4.0;
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 20.0;
  static const double radius2XL = 24.0;
  static const double radius3XL = 32.0;
  static const double radiusFull = 999.0;

  // ============ ICON SIZES ============
  static const double iconXS = 16.0;
  static const double iconS = 20.0;
  static const double iconM = 24.0;
  static const double iconL = 28.0;
  static const double iconXL = 32.0;
  static const double icon2XL = 40.0;
  static const double icon3XL = 48.0;

  // ============ AVATAR SIZES ============
  static const double avatarXS = 24.0;
  static const double avatarS = 32.0;
  static const double avatarM = 40.0;
  static const double avatarL = 56.0;
  static const double avatarXL = 80.0;
  static const double avatar2XL = 120.0;

  // ============ BUTTON HEIGHTS ============
  static const double buttonHeightS = 40.0;
  static const double buttonHeightM = 48.0;
  static const double buttonHeightL = 56.0;

  // ============ ELEVATION ============
  static const double elevationNone = 0.0;
  static const double elevationS = 2.0;
  static const double elevationM = 4.0;
  static const double elevationL = 8.0;
  static const double elevationXL = 12.0;

  // ============ OPACITY ============
  static const double opacityDisabled = 0.4;
  static const double opacityLight = 0.6;
  static const double opacityMedium = 0.8;

  // ============ MOOD KEYS (No emoji - use string keys) ============
  static const String moodAngry = 'angry';
  static const String moodSad = 'sad';
  static const String moodAnxious = 'anxious';
  static const String moodFrustrated = 'frustrated';

  static const List<String> moodKeys = [
    'angry',
    'sad',
    'anxious',
    'frustrated',
  ];

  static const Map<String, String> moodLabels = {
    'angry': 'রাগান্বিত',
    'sad': 'দুঃখিত',
    'anxious': 'উদ্বিগ্ন',
    'frustrated': 'বিরক্ত',
  };

  // ============ MESSAGES ============
  static const String postSuccessMessage = 'আপনার কথা শেয়ার হয়েছে!';
  static const String postDeletedMessage = 'পোস্ট মুছে ফেলা হয়েছে';
  static const String commentSuccessMessage = 'মন্তব্য যুক্ত হয়েছে';
  static const String loginSuccessMessage = 'স্বাগতম!';
  static const String signupSuccessMessage = 'অ্যাকাউন্ট তৈরি হয়েছে!';
  static const String passwordResetMessage =
      'পাসওয়ার্ড রিসেট লিংক পাঠানো হয়েছে';

  // ============ ERROR MESSAGES ============
  static const String errorGeneric = 'কিছু ভুল হয়েছে, আবার চেষ্টা করুন';
  static const String errorNetwork = 'ইন্টারনেট সংযোগ নেই';
  static const String errorInvalidEmail = 'সঠিক ইমেইল দিন';
  static const String errorWeakPassword =
      'পাসওয়ার্ড কমপক্ষে ৮ অক্ষরের হতে হবে';
  static const String errorPasswordMismatch = 'পাসওয়ার্ড মিলছে না';
  static const String errorUserNotFound = 'ব্যবহারকারী পাওয়া যায়নি';
  static const String errorWrongPassword = 'ভুল পাসওয়ার্ড';
  static const String errorEmailInUse =
      'এই ইমেইল আগে থেকেই ব্যবহৃত';
  static const String errorUsernameInUse =
      'এই ইউজারনেম নেওয়া হয়ে গেছে';

  // ============ FIELD LABELS ============
  static const String labelEmail = 'ইমেইল';
  static const String labelPassword = 'পাসওয়ার্ড';
  static const String labelUsername = 'ইউজারনেম';
  static const String labelConfirmPassword = 'পাসওয়ার্ড নিশ্চিত করুন';
  static const String labelNewPassword = 'নতুন পাসওয়ার্ড';
  static const String labelPostContent = 'মনের কথা লিখুন...';
  static const String labelComment = 'মন্তব্য করুন...';
}