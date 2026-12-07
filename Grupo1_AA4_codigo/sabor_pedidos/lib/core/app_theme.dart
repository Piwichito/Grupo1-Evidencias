import 'package:flutter/material.dart';

/// Colores y tema general de la aplicación.
/// Centralizar el estilo aquí evita repetir colores en cada pantalla.
/// AA3: cambio de nivel estético (paleta verde azulado y ámbar, campos con bordes redondeados).
class AppColors {
  AppColors._(); // Clase de utilidad: no se instancia.

  static const Color primario = Color(0xFF00695C); // verde azulado
  static const Color secundario = Color(0xFFFFB300); // ámbar
  static const Color fondo = Color(0xFFF5F9F8);
  static const Color texto = Color(0xFF263238);
}

class AppTheme {
  AppTheme._();

  static ThemeData get claro {
    final esquema = ColorScheme.fromSeed(
      seedColor: AppColors.primario,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      scaffoldBackgroundColor: AppColors.fondo,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primario,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primario,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
