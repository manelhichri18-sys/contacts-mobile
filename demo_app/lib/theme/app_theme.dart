import 'package:flutter/material.dart';

class AppPalette {
  static const Color fond = Color(0xFF115E59);
  static const Color principal = Color(0xFF0D9488);
  static const Color principalClair = Color(0xFF5EEAD4);
  static const Color menthe = Color(0xFFF0FDFA);
  static const Color texte = Color(0xFF2F3E46);
  static const Color texteDoux = Color(0xFF7A8B8F);
  static const Color accent = Color(0xFFE29578);
  static const Color favori = Color(0xFFF59E0B);
}

class AppTheme {
  static const BoxDecoration backgroundDecoration = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: <Color>[
        Color(0xFF0F766E),
        AppPalette.fond,
        Color(0xFF0A3C3E),
      ],
    ),
  );

  static BoxDecoration get cardDecoration => BoxDecoration(
    color: Colors.white.withValues(alpha: 0.96),
    borderRadius: BorderRadius.circular(28),
    border: Border.all(
      color: Colors.white.withValues(alpha: 0.4),
      width: 1,
    ),
    boxShadow: const <BoxShadow>[
      BoxShadow(
        color: Color(0x1E2F3E46),
        blurRadius: 28,
        offset: Offset(0, 14),
      ),
    ],
  );

  static InputDecoration inputDecoration(
    String label,
    IconData icon, {
    Widget? suffix,
    double radius = 16,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppPalette.texteDoux),
      prefixIcon: Icon(icon, color: AppPalette.principal),
      suffixIcon: suffix,
      filled: true,
      fillColor: AppPalette.menthe,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: const BorderSide(color: AppPalette.principal, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: const BorderSide(color: AppPalette.accent, width: 1.4),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: const BorderSide(color: AppPalette.accent, width: 1.8),
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppPalette.fond,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppPalette.principal,
        primary: AppPalette.principal,
        secondary: AppPalette.principalClair,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppPalette.fond,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbVisibility: const WidgetStatePropertyAll<bool>(true),
        trackVisibility: const WidgetStatePropertyAll<bool>(true),
        thickness: const WidgetStatePropertyAll<double>(8),
        radius: const Radius.circular(8),
        thumbColor: WidgetStatePropertyAll<Color>(
          AppPalette.principalClair.withValues(alpha: 0.95),
        ),
        trackColor: WidgetStatePropertyAll<Color>(
          Colors.white.withValues(alpha: 0.16),
        ),
      ),
    );
  }
}
