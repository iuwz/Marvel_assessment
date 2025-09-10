import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: const Color(0xFF0E1318),
    colorScheme: base.colorScheme.copyWith(
      primary: const Color(0xFFE62429), 
      secondary: Colors.white,
    ),
    textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
      headlineMedium: GoogleFonts.inter(
        fontWeight: FontWeight.w700,
        fontSize: 22,
        letterSpacing: 0.2,
      ),
      titleLarge: GoogleFonts.inter(
        fontWeight: FontWeight.w700,
        fontSize: 18,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 15,
        height: 1.4,
      ),
      labelLarge: GoogleFonts.inter(
        fontWeight: FontWeight.w700,
        fontSize: 16,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0E1318),
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
  );
}

const kEdgePadding = 16.0;

const kDarkGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0x00161616), Color(0xFF0E1318)],
  stops: [0.0, 0.75],
);
