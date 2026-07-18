import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Palette
  static const Color primaryLight = Color(0xFF6C63FF);
  static const Color primaryDark = Color(0xFF8B83FF);
  static const Color secondaryLight = Color(0xFFFF6584);
  static const Color secondaryDark = Color(0xFFFF8FA3);

  // Background
  static const Color backgroundLight = Color(0xFFF8F9FE);
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color cardDark = Color(0xFF2A2A2A);

  // Priority Colors
  static const Color priorityHigh = Color(0xFFFF6B6B);
  static const Color priorityMedium = Color(0xFFFFB347);
  static const Color priorityLow = Color(0xFF77DD77);

  // Category Colors
  static const Color categoryPersonal = Color(0xFF6C63FF);
  static const Color categoryWork = Color(0xFFFF6584);
  static const Color categoryHealth = Color(0xFF77DD77);
  static const Color categoryShopping = Color(0xFFFFB347);
  static const Color categoryEducation = Color(0xFF4ECDC4);
  static const Color categoryFinance = Color(0xFF45B7D1);
  static const Color categoryOther = Color(0xFF96CEB4);

  // Text
  static const Color textPrimaryLight = Color(0xFF2D3142);
  static const Color textSecondaryLight = Color(0xFF9098B1);
  static const Color textPrimaryDark = Color(0xFFF8F9FE);
  static const Color textSecondaryDark = Color(0xFF8D99AE);

  // Misc
  static const Color dividerLight = Color(0xFFE8ECF4);
  static const Color dividerDark = Color(0xFF333333);
  static const Color success = Color(0xFF77DD77);
  static const Color error = Color(0xFFFF6B6B);
  static const Color white = Colors.white;

  static Color getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'personal':
        return categoryPersonal;
      case 'work':
        return categoryWork;
      case 'health':
        return categoryHealth;
      case 'shopping':
        return categoryShopping;
      case 'education':
        return categoryEducation;
      case 'finance':
        return categoryFinance;
      default:
        return categoryOther;
    }
  }

  static Color getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return priorityHigh;
      case 'medium':
        return priorityMedium;
      case 'low':
        return priorityLow;
      default:
        return priorityMedium;
    }
  }
}
