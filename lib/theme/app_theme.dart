import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/app_state.dart';

/// Design System oficial CCB Social Berardo com suporte a Modo Claro e Modo Escuro real.
class AppTheme {
  // Cores Primárias da Marca
  static const Color primaryTeal = Color(0xFF1B8B97);
  static const Color primaryTealDark = Color(0xFF146C78);
  static const Color primaryTealLight = Color(0xFFE2F4F6);
  static const Color primaryBlue = Color(0xFF2B4C7E);
  static const Color primaryBlueLight = Color(0xFFEBF1F9);
  static const Color primaryOrange = Color(0xFFFF6B35);
  static const Color primaryOrangeEnd = Color(0xFFFF8800);
  static const Color primaryOrangeLight = Color(0xFFFFF0EB);
  static const Color navRed = Color(0xFFD9232E);

  // Cores Neutras e de Apoio
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color white = Color(0xFFFFFFFF);

  // Cores de Feedback (Status)
  static const Color successGreen = Color(0xFF10B981);
  static const Color warningAmber = Color(0xFFF59E0B);

  // Cores dinâmicas conforme Modo Escuro / Claro
  static bool get isDark => AppState.instance.isDarkMode;

  static Color get scaffoldBg => isDark ? const Color(0xFF0F172A) : slate100;
  static Color get cardBg => isDark ? const Color(0xFF1E293B) : white;
  static Color get inputBg => isDark ? const Color(0xFF0F172A) : slate100;
  static Color get borderColor => isDark ? const Color(0xFF334155) : slate200;
  static Color get inputBorderColor =>
      isDark ? const Color(0xFF475569) : slate300;
  static Color get textPrimary => isDark ? const Color(0xFFF8FAFC) : slate900;
  static Color get textSecondary =>
      isDark ? const Color(0xFF94A3B8) : slate500;

  // Gradientes oficiais do Figma
  static LinearGradient get headerGradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isDark
            ? const [
                Color(0xFF172A46),
                Color(0xFF115E67),
              ]
            : const [
                Color(0xFF2B4C7E),
                Color(0xFF1B8B97),
              ],
      );

  static const LinearGradient orangeButtonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFFFF6B35),
      Color(0xFFFF8800),
    ],
  );

  // Tokens de Border Radius
  static const double radiusIcon = 8.0;
  static const double radiusInput = 16.0;
  static const double radiusCard = 16.0;
  static const double radiusHeaderBottom = 28.0;

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withOpacity(isDark ? 0.25 : 0.05),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];

  // Tipografia adaptativa ao Modo Escuro
  static TextStyle h1({Color? color, double fontSize = 24}) =>
      GoogleFonts.outfit(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: color ?? white,
      );

  static TextStyle h2({Color? color, double fontSize = 16}) =>
      GoogleFonts.outfit(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: color ?? textPrimary,
      );

  static TextStyle h3({Color? color, double fontSize = 14}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: color ?? textPrimary,
      );

  static TextStyle body({
    Color? color,
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w400,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color ?? textPrimary,
      );

  static TextStyle label({Color? color, double fontSize = 12}) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        color: color ?? textPrimary,
      );

  static TextStyle caption({
    Color? color,
    double fontSize = 10,
    FontWeight fontWeight = FontWeight.w600,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color ?? textSecondary,
      );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: slate100,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryTeal,
        brightness: Brightness.light,
        primary: primaryTeal,
        secondary: primaryOrange,
        surface: white,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0F172A),
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryTeal,
        brightness: Brightness.dark,
        primary: primaryTeal,
        secondary: primaryOrange,
        surface: const Color(0xFF1E293B),
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(
        ThemeData.dark().textTheme,
      ),
    );
  }
}
