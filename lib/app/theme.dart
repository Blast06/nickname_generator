import 'package:flutter/material.dart';

/// Colores del icono: ninja negro sobre naranja. Un solo tema, oscuro.
abstract final class AppColors {
  static const fondo = Color(0xFF14110F);
  static const tarjeta = Color(0xFF221D19);
  static const borde = Color(0xFF3A322B);
  static const naranja = Color(0xFFF9A825);
  static const texto = Color(0xFFFFF7EC);
  static const suave = Color(0xFFB9AC9D);
  static const cabe = Color(0xFF6FDC8C);
  static const noCabe = Color(0xFFFF8A73);
}

abstract final class AppTheme {
  /// Solo para tool/capturas_test.dart: en las pruebas no hay fuentes del
  /// teléfono para dibujar los símbolos.
  @visibleForTesting
  static List<String> fuentes = const [];

  static ThemeData get tema {
    final esquema =
        ColorScheme.fromSeed(
          seedColor: AppColors.naranja,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.naranja,
          onPrimary: AppColors.fondo,
          secondaryContainer: AppColors.naranja,
          onSecondaryContainer: AppColors.fondo,
          surface: AppColors.fondo,
          onSurface: AppColors.texto,
          onSurfaceVariant: AppColors.suave,
          outline: AppColors.borde,
          outlineVariant: AppColors.borde,
        );
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      fontFamily: fuentes.firstOrNull,
      fontFamilyFallback: fuentes,
      scaffoldBackgroundColor: AppColors.fondo,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.fondo,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppColors.tarjeta,
        indicatorColor: AppColors.naranja,
      ),
      cardTheme: CardThemeData(
        color: AppColors.tarjeta,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: forma,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: forma,
          minimumSize: const Size(48, 48),
          textStyle: TextStyle(
            fontFamily: fuentes.firstOrNull,
            fontFamilyFallback: fuentes,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.tarjeta,
        selectedColor: AppColors.naranja,
        side: const BorderSide(color: AppColors.borde),
        showCheckmark: false,
        shape: const StadiumBorder(),
        labelStyle: TextStyle(
          fontFamily: fuentes.firstOrNull,
          fontFamilyFallback: fuentes,
          color: AppColors.texto,
        ),
        secondaryLabelStyle: TextStyle(
          fontFamily: fuentes.firstOrNull,
          fontFamilyFallback: fuentes,
          color: AppColors.fondo,
          fontWeight: FontWeight.w700,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.naranja,
        foregroundColor: AppColors.fondo,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.tarjeta,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borde),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borde),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.texto,
        contentTextStyle: const TextStyle(
          color: AppColors.fondo,
          fontWeight: FontWeight.w700,
        ),
        shape: forma,
      ),
    );
  }
}
