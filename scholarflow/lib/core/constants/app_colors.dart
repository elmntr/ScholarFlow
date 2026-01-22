import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Modern Dark Theme with Vibrant Accents
  // Primary - Electric Blue/Cyan
  static const Color primary = Color(0xFF00D4FF);
  static const Color primaryLight = Color(0xFF5EE7FF);
  static const Color primaryDark = Color(0xFF00A8CC);
  static const Color primaryGradientStart = Color(0xFF667EEA);
  static const Color primaryGradientEnd = Color(0xFF764BA2);

  // Accent Gradient - Vibrant Purple to Pink
  static const Color accentStart = Color(0xFFFF6B6B);
  static const Color accentEnd = Color(0xFFFFE66D);

  // Secondary - Mint Green
  static const Color secondary = Color(0xFF00F5A0);
  static const Color secondaryLight = Color(0xFF00D9F5);
  static const Color secondaryDark = Color(0xFF00C78C);

  // Accent Colors for Courses - Vibrant neon palette
  static const Color courseRed = Color(0xFFFF6B6B);
  static const Color courseOrange = Color(0xFFFF9F43);
  static const Color courseYellow = Color(0xFFFECA57);
  static const Color courseGreen = Color(0xFF1DD1A1);
  static const Color courseTeal = Color(0xFF00D2D3);
  static const Color courseBlue = Color(0xFF54A0FF);
  static const Color coursePurple = Color(0xFFA29BFE);
  static const Color coursePink = Color(0xFFFF9FF3);

  // Status Colors
  static const Color success = Color(0xFF00F5A0);
  static const Color warning = Color(0xFFFFE66D);
  static const Color error = Color(0xFFFF6B6B);
  static const Color info = Color(0xFF54A0FF);

  // Task Status Colors
  static const Color notStarted = Color(0xFF636E72);
  static const Color inProgress = Color(0xFF54A0FF);
  static const Color completed = Color(0xFF00F5A0);

  // Priority Colors - Vibrant
  static const Color priorityLow = Color(0xFF00D2D3);
  static const Color priorityMedium = Color(0xFFFECA57);
  static const Color priorityHigh = Color(0xFFFF9F43);
  static const Color priorityUrgent = Color(0xFFFF6B6B);

  // Priority Color aliases
  static const Color low = priorityLow;
  static const Color medium = priorityMedium;
  static const Color high = priorityHigh;
  static const Color urgent = priorityUrgent;

  // Dark Mode Base Colors
  static const Color background = Color(0xFF0D1117);
  static const Color surface = Color(0xFF161B22);
  static const Color surfaceLight = Color(0xFF21262D);
  static const Color cardBackground = Color(0xFF1C2128);

  // Text Colors
  static const Color textPrimary = Color(0xFFF0F6FC);
  static const Color textSecondary = Color(0xFF8B949E);
  static const Color textHint = Color(0xFF6E7681);

  // Border & Divider
  static const Color border = Color(0xFF30363D);
  static const Color divider = Color(0xFF21262D);
  static const Color cardShadow = Color(0x40000000);

  // Glass effect colors
  static const Color glassWhite = Color(0x1AFFFFFF);
  static const Color glassBorder = Color(0x33FFFFFF);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF6B6B), Color(0xFFFFE66D)],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00F5A0), Color(0xFF00D9F5)],
  );

  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1A1A2E), Color(0xFF0D1117)],
  );

  static const _courseColors = [
    courseRed,
    courseOrange,
    courseYellow,
    courseGreen,
    courseTeal,
    courseBlue,
    coursePurple,
    coursePink,
  ];

  // Get color for course code (by course code string)
  static Color getCourseColor(String courseCode) {
    final index = courseCode.hashCode.abs() % _courseColors.length;
    return _courseColors[index];
  }

  // Get color by index
  static Color getCourseColorByIndex(int index) {
    return _courseColors[index % _courseColors.length];
  }
}
