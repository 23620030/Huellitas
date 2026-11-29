import 'package:flutter/material.dart';

class HuellitasTheme {
  // Colores principales
  static const Color morado = Color(0xFF8667A8);
  static const Color moradoOscuro = Color(0xFF514064);

  // Colores de fondo
  static const Color fondo = Color(0xFFF5EFF9);
  static const Color blanco = Color(0xFFFFFFFF);

  // Colores complementarios
  static const Color rosa = Color(0xFFE8B8C9);
  static const Color verde = Color(0xFFE3F2EA);
  static const Color verdeTexto = Color(0xFF39745A);

  // Textos y bordes
  static const Color textoSecundario = Color(0xFF857A91);
  static const Color borde = Color(0xFFE5DCEB);

  // Colores de estados
  static const Color pendiente = Color(0xFFFFF0D8);
  static const Color rechazada = Color(0xFFF9E5EA);

  static ThemeData obtenerTema() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: fondo,
      colorScheme: ColorScheme.fromSeed(
        seedColor: morado,
        primary: morado,
        secondary: rosa,
        surface: blanco,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: fondo,
        foregroundColor: moradoOscuro,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: blanco,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: const TextStyle(
          color: textoSecundario,
          fontSize: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: borde),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: borde),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: morado,
            width: 1.5,
          ),
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: moradoOscuro,
          fontWeight: FontWeight.bold,
        ),
        titleLarge: TextStyle(
          color: moradoOscuro,
          fontWeight: FontWeight.bold,
        ),
        titleMedium: TextStyle(
          color: moradoOscuro,
          fontWeight: FontWeight.w700,
        ),
        bodyMedium: TextStyle(
          color: moradoOscuro,
        ),
        bodySmall: TextStyle(
          color: textoSecundario,
        ),
      ),
    );
  }
}
