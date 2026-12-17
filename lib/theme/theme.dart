import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Palette FedelTea: blu notte + teal/menta del brand board
const _lightScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF0B7A65),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFDDF5EE),
  onPrimaryContainer: Color(0xFF075C4C),
  secondary: Color(0xFF0B1A2C),
  onSecondary: Color(0xFFFFFFFF),
  tertiary: Color(0xFF2ED3AE),
  onTertiary: Color(0xFF07111D),
  error: Color(0xFFB3203A),
  onError: Color(0xFFFFFFFF),
  surface: Color(0xFFFFFFFF),
  onSurface: Color(0xFF0B1A2C),
  surfaceContainer: Color(0xFFFFFFFF),
  surfaceContainerHighest: Color(0xFFEEF3F4),
  onSurfaceVariant: Color(0xFF4F5F6E),
  outline: Color(0xFFDCE4E7),
);

const _darkScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF2ED3AE),
  onPrimary: Color(0xFF07111D),
  primaryContainer: Color(0xFF123A33),
  onPrimaryContainer: Color(0xFF7FE6C7),
  secondary: Color(0xFF2ED3AE),
  onSecondary: Color(0xFF07111D),
  tertiary: Color(0xFF7FE6C7),
  onTertiary: Color(0xFF07111D),
  error: Color(0xFFF06A7A),
  onError: Color(0xFF3B0B14),
  surface: Color(0xFF0F1C2B),
  onSurface: Color(0xFFEAF1F4),
  surfaceContainer: Color(0xFF0F1C2B),
  surfaceContainerHighest: Color(0xFF16263A),
  onSurfaceVariant: Color(0xFF9FB1BF),
  outline: Color(0xFF223649),
);

// Font dei titoli (simile al logo)
TextStyle titleFont({double size = 30, FontWeight weight = FontWeight.w700, Color? color}) {
  return GoogleFonts.outfit(fontSize: size, fontWeight: weight, color: color);
}

class AppTheme {
  static final light = ThemeData(
    useMaterial3: true,
    colorScheme: _lightScheme,
    scaffoldBackgroundColor: const Color(0xFFF3F6F7),
    fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
  );

  static final dark = ThemeData(
    useMaterial3: true,
    colorScheme: _darkScheme,
    scaffoldBackgroundColor: const Color(0xFF07111D),
    fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
  );
}

// Colori delle carte: uguali in chiaro e scuro, testo sempre bianco
const cardColors = [
  Color(0xFF0B7A65), // Teal
  Color(0xFF12263D), // Navy
  Color(0xFF2F4AA8), // Blu
  Color(0xFFB4421B), // Ruggine
  Color(0xFF7A2E8C), // Prugna
  Color(0xFF8A5A00), // Ambra
  Color(0xFF3D6B1F), // Bosco
];

const cardCategories = ['Spesa', 'Farmacia', 'Abbigliamento', 'Casa', 'Carburante', 'Altro'];
