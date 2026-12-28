import 'package:flutter/material.dart';

class AppTheme {
  // Couleurs tirées du logo FLF et du badge « 91.2 » de la RFF.
  static const Color ink = Color(0xFF2A1238);
  static const Color primaryColor = Color(0xFF6B2C91);
  static const Color onAir = Color(0xFFFF3D9A); // réservé au direct
  static const Color mist = Color(0xFFF1EAF6);
  static const Color muted = Color(0xFF665772);
  static const Color lilac = Color(0xFFD9C3E8);

  static const LinearGradient mainGradient = LinearGradient(
    colors: [ink, primaryColor],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Titres : Archivo large et gras, dans l'esprit du logo de la RFF.
  static TextStyle display(double size, {Color color = ink}) => TextStyle(
        fontFamily: 'Archivo',
        fontSize: size,
        height: 1.12,
        color: color,
        fontWeight: FontWeight.w800,
        fontVariations: const [
          FontVariation('wght', 800),
          FontVariation('wdth', 118),
        ],
      );

  static TextStyle body(
    double size, {
    Color color = ink,
    int weight = 400,
  }) =>
      TextStyle(
        fontFamily: 'Archivo',
        fontSize: size,
        height: 1.4,
        color: color,
        fontWeight: FontWeight.values[(weight ~/ 100) - 1],
        fontVariations: [
          FontVariation('wght', weight.toDouble()),
          const FontVariation('wdth', 100),
        ],
      );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Archivo',
      primaryColor: primaryColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        surface: Colors.white,
        onSurface: ink,
      ),
      scaffoldBackgroundColor: mist,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: mist,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: ink),
        titleTextStyle: display(20),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }
}
