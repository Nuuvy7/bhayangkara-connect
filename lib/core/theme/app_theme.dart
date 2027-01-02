import 'package:flutter/material.dart';

/// Sistem desain terpusat Bhayangkara Connect.
/// Palet: Navy Blue (kelembagaan), White (bersih), Gold (penghargaan).
/// DILARANG hardcode warna di widget — selalu ambil dari sini.
abstract class AppColors {
  static const Color navyDark = Color(0xFF0A192F);
  static const Color navy = Color(0xFF102A43);
  static const Color navySoft = Color(0xFF1B3A5C);
  static const Color white = Color(0xFFFFFFFF);
  static const Color softGray = Color(0xFFF0F4F8);
  /// Aksen utama di atas latar navy: champagne terang (pengganti emas klasik
  /// yang sulit terlihat di luar ruangan).
  static const Color gold = Color(0xFFF2CC5D);
  static const Color goldSoft = Color(0xFFE3B23C);
  /// Emas gelap khusus TEKS di atas latar putih agar kontras terbaca di lapangan.
  /// Aksen untuk TEKS di atas latar putih: bronze gelap berkelas.
  static const Color goldText = Color(0xFF7A5217);
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFED6C02);
  static const Color danger = Color(0xFFC62828);
  static const Color textPrimary = Color(0xFF101828);
  static const Color textSecondary = Color(0xFF475467);
}

class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.light(
      primary: AppColors.navy,
      secondary: AppColors.goldSoft,
      surface: AppColors.white,
      error: AppColors.danger,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.softGray,
      // Teks tubuh default memakai warna gelap berkontras tinggi
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: AppColors.textPrimary, height: 1.4),
        bodySmall: TextStyle(color: AppColors.textSecondary, height: 1.35),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.navy,
        foregroundColor: AppColors.white,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 2,
        shadowColor: Colors.black26,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.navy,
          foregroundColor: AppColors.white,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          side: const BorderSide(color: AppColors.navy),
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.navy, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      chipTheme: ChipThemeData(
        checkmarkColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        selectedColor: AppColors.navy,
        backgroundColor: AppColors.white,
        labelStyle: const TextStyle(color: AppColors.textPrimary),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.navy.withValues(alpha: 0.12),
        labelTextStyle: const WidgetStatePropertyAll(
          TextStyle(
            fontSize: 11,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: Colors.grey.shade200),
      // Tab di atas AppBar navy: label putih agar selalu terbaca
      tabBarTheme: const TabBarThemeData(
        labelColor: AppColors.white,
        unselectedLabelColor: Colors.white70,
        indicatorColor: AppColors.gold,
      ),
    );
  }
}
