import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_fonts.dart';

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

class MavioRadii {
  static const r10 = Radius.circular(10);
  static const r12 = Radius.circular(12);
  static const r14 = Radius.circular(14);
  static const r16 = Radius.circular(16);
  static const r18 = Radius.circular(18);
  static const r22 = Radius.circular(22);
  static const r26 = Radius.circular(26);
}

class MavioText {
  static TextStyle baloo({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.baloo2(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle poppins({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle teluguSerif({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.notoSerifTelugu(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }
}

ThemeData buildTheme(String? languageCode) {
  final base = ThemeData.dark(useMaterial3: true);
  final basePoppins = GoogleFonts.poppinsTextTheme(base.textTheme);
  final localized = AppFonts.textThemeForLanguage(languageCode, basePoppins);

  // Use Baloo 2 for display/brand-y headings (matches the JSX comps),
  // while keeping body text in Poppins / localized families.
  final textTheme = localized.copyWith(
    displayLarge: MavioText.baloo(
      fontSize: localized.displayLarge?.fontSize,
      fontWeight: FontWeight.w800,
      height: localized.displayLarge?.height,
      letterSpacing: -0.8,
      color: MavioColors.textPrimary,
    ),
    displayMedium: MavioText.baloo(
      fontSize: localized.displayMedium?.fontSize,
      fontWeight: FontWeight.w800,
      height: localized.displayMedium?.height,
      letterSpacing: -0.6,
      color: MavioColors.textPrimary,
    ),
    displaySmall: MavioText.baloo(
      fontSize: localized.displaySmall?.fontSize,
      fontWeight: FontWeight.w800,
      height: localized.displaySmall?.height,
      letterSpacing: -0.5,
      color: MavioColors.textPrimary,
    ),
    headlineMedium: MavioText.baloo(
      fontSize: localized.headlineMedium?.fontSize,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.4,
      color: MavioColors.textPrimary,
    ),
    headlineSmall: MavioText.baloo(
      fontSize: localized.headlineSmall?.fontSize,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.3,
      color: MavioColors.textPrimary,
    ),
    titleLarge: MavioText.baloo(
      fontSize: localized.titleLarge?.fontSize,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.2,
      color: MavioColors.textPrimary,
    ),
  ).apply(
    bodyColor: MavioColors.textPrimary,
    displayColor: MavioColors.textPrimary,
  );

  final inputBorder = OutlineInputBorder(
    borderRadius: const BorderRadius.all(MavioRadii.r14),
    borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
  );

  return base.copyWith(
    scaffoldBackgroundColor: MavioColors.inkDeep,
    primaryColor: MavioColors.saffron,
    colorScheme: const ColorScheme.dark(
      primary: MavioColors.saffron,
      secondary: MavioColors.gold,
      surface: MavioColors.inkSurf,
      error: Color(0xFFCF6679),
    ),
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: MavioColors.inkDeep,
      elevation: 0,
      titleTextStyle: MavioText.baloo(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.2,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: MavioColors.inkDeep,
      selectedItemColor: MavioColors.saffron,
      unselectedItemColor: MavioColors.textMuted,
    ),
    iconTheme: IconThemeData(color: Colors.white.withValues(alpha: 0.78)),
    dividerColor: Colors.white.withValues(alpha: 0.08),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: MavioColors.inkSurf,
      modalBackgroundColor: MavioColors.inkSurf,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: MavioRadii.r26),
      ),
      showDragHandle: false,
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Colors.white.withValues(alpha: 0.06),
      selectedColor: MavioColors.saffron,
      labelStyle: textTheme.labelLarge?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: Colors.white.withValues(alpha: 0.78),
      ),
      secondaryLabelStyle: textTheme.labelLarge?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
      side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.06),
      hintStyle: textTheme.bodyMedium?.copyWith(
        color: Colors.white.withValues(alpha: 0.55),
      ),
      prefixIconColor: Colors.white.withValues(alpha: 0.55),
      suffixIconColor: Colors.white.withValues(alpha: 0.55),
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: MavioColors.saffron.withValues(alpha: 0.55)),
      ),
      errorBorder: inputBorder.copyWith(
        borderSide: const BorderSide(color: Color(0xFFCF6679)),
      ),
      focusedErrorBorder: inputBorder.copyWith(
        borderSide: const BorderSide(color: Color(0xFFCF6679), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
  );
}

ThemeData mavioTheme() => buildTheme(null);
