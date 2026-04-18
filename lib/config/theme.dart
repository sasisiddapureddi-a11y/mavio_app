import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MavioColors {
  static const saffron = Color(0xFFFF6B00);
  static const gold = Color(0xFFFFB800);
  static const darkBg = Color(0xFF0F0A1E);
  static const inkDeep = Color(0xFF0A0714);
  static const cardBg = Color(0xFF1A1040);
  static const inkSurf = Color(0xFF1C1730);
  static const inkCard = Color(0xFF241F3A);
  static const glass = Color(0x0FFFFFFF);
  static const glassBorder = Color(0x17FFFFFF);
  static const textPrimary = Colors.white;
  static const textSecondary = Color(0x99FFFFFF);
  static const textMuted = Color(0x59FFFFFF);
  static const saffronDim = Color(0x2EFF6B00);
  static const saffronBorder = Color(0x73FF6B00);
}

class MavioGradients {
  static const brand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF6B00), Color(0xFFF5A623)],
  );

  static const inkDeep = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A0714), Color(0xFF150F28), Color(0xFF1E1538)],
    stops: [0.0, 0.55, 1.0],
  );

  static const festive = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF7B1D1D),
      Color(0xFFC0392B),
      Color(0xFFFF6B00),
      Color(0xFFF5A623),
    ],
    stops: [0.0, 0.4, 0.8, 1.0],
  );

  static const c1 = LinearGradient(
    begin: Alignment(-0.3, -1),
    end: Alignment(0.3, 1),
    colors: [Color(0xFF110529), Color(0xFF3B1578)],
  );
  static const c2 = LinearGradient(
    begin: Alignment(-0.3, -1),
    end: Alignment(0.3, 1),
    colors: [Color(0xFF021B14), Color(0xFF0A5C3E)],
  );
  static const c3 = LinearGradient(
    begin: Alignment(-0.3, -1),
    end: Alignment(0.3, 1),
    colors: [Color(0xFF1E0505), Color(0xFF8B1A1A)],
  );
  static const c4 = LinearGradient(
    begin: Alignment(-0.3, -1),
    end: Alignment(0.3, 1),
    colors: [Color(0xFF020C1F), Color(0xFF0E3B8A)],
  );
  static const c5 = LinearGradient(
    begin: Alignment(-0.3, -1),
    end: Alignment(0.3, 1),
    colors: [Color(0xFF160D00), Color(0xFF7C4400)],
  );
  static const c6 = LinearGradient(
    begin: Alignment(-0.3, -1),
    end: Alignment(0.3, 1),
    colors: [Color(0xFF0D0021), Color(0xFF5A1A8A)],
  );
}

ThemeData mavioTheme() {
  final base = ThemeData.dark();
  return base.copyWith(
    scaffoldBackgroundColor: MavioColors.inkDeep,
    primaryColor: MavioColors.saffron,
    colorScheme: const ColorScheme.dark(
      primary: MavioColors.saffron,
      secondary: MavioColors.gold,
      surface: MavioColors.inkSurf,
      error: Color(0xFFCF6679),
    ),
    textTheme: GoogleFonts.dmSansTextTheme(base.textTheme).apply(
      bodyColor: MavioColors.textPrimary,
      displayColor: MavioColors.textPrimary,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: MavioColors.inkDeep,
      elevation: 0,
      titleTextStyle: GoogleFonts.dmSans(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: MavioColors.inkDeep,
      selectedItemColor: MavioColors.saffron,
      unselectedItemColor: MavioColors.textMuted,
    ),
  );
}
