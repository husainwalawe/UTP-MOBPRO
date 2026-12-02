import 'package:flutter/material.dart';

/// Tema aplikasi: putih (utama), biru (aksen), abu-abu muda (pendukung)
class AppTheme {
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color background = Color(0xFFF5F7FA);
  static const Color softGrey = Color(0xFFE5E7EB);
  static const Color textDark = Color(0xFF111827);
  static const Color textGrey = Color(0xFF6B7280);
  static const Color danger = Color(0xFFDC2626);
  static const Color success = Color(0xFF16A34A);

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        colorSchemeSeed: primaryBlue,
        scaffoldBackgroundColor: background,
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleTextStyle: TextStyle(
            color: textDark,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
          iconTheme: IconThemeData(color: textDark),
        ),
      );

  /// Icon untuk tiap kategori
  static IconData categoryIcon(String category) {
    switch (category) {
      case 'Kuliah':
        return Icons.school_rounded;
      case 'Praktikum':
        return Icons.science_rounded;
      case 'Pribadi':
        return Icons.person_rounded;
      default:
        return Icons.label_rounded;
    }
  }

  /// Warna untuk tiap kategori
  static Color categoryColor(String category) {
    switch (category) {
      case 'Kuliah':
        return const Color(0xFF2563EB);
      case 'Praktikum':
        return const Color(0xFF7C3AED);
      case 'Pribadi':
        return const Color(0xFF0891B2);
      default:
        return const Color(0xFF6B7280);
    }
  }
}
