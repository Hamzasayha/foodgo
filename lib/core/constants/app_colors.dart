import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // 1. الألوان الأساسية لهوية التطبيق (Brand Colors)
  static const Color primary = Color(0xFFEF2A39);      // البنفسجي الأساسي
  static const Color primaryLight = Color(0xFFBB86FC); // بنفسجي فاتح (للتدرجات أو اللمسات)
  static const Color secondary = Color(0xFF03DAC6);    // اللون الثانوي (للأزرار الفرعية أو الـ FAB)

  // 2. ألوان الخلفيات (Background Colors)
  static const Color background = Color(0xFFFFFFFF);      // خلفية البطاقات (Cards) والحقول البيضاء

  // 3. ألوان النصوص (Text Colors)
  static const Color textPrimary = Color(0xFF3C2F2F);  
  static const Color textSecondary = Color(0xFF6A6A6A);// للنصوص الفرعية والرموز (رمادي)
  static const Color textLight = Color(0xFFF5F5F5);   
  static const Color textButton= Color(0xFFFFFFFF);

  // 4. ألوان الحالات والأنظمة (System/Status Colors)
  static const Color success = Color(0xFF4CAF50);      // الأخضر لحالات النجاح أو إتمام الدفع
  static const Color error = Color(0xFFD32F2F);        // الأحمر للرسائل التحذيرية أو الأخطاء
  static const Color border = Color(0xFFE0E0E0);       // للحدود والفواصل بين العناصر
}