import 'package:flutter/material.dart';
import 'app_colors.dart'; // لاستخدام الألوان التي أنشأناها سابقاً

class AppTextStyles {
  AppTextStyles._();

  // العناوين الضخمة (مثل شاشات الترحيب)
  static const TextStyle headingLarge = TextStyle(
    fontSize: 45,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    fontFamily: 'Lobster-Regular', // إذا كنت تستخدم خط مخصص مثل ك those
  );

  // عناوين الشاشات العادية والبطاقات
  static const TextStyle headingMedium = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  // النصوص الفرعية والوصف
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // النصوص داخل الأزرار
  static const TextStyle buttonText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: AppColors.textLight,
  );
}