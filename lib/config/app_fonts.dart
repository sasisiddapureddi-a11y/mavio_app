import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppFonts {
  static const _telugu = 'NotoSansTelugu';
  static const _devanagari = 'NotoSansDevanagari';

  static const _devanagariCodes = {'hi', 'mr'};

  static String familyForLanguage(String? languageCode) {
    if (languageCode == 'te') return _telugu;
    if (_devanagariCodes.contains(languageCode)) return _devanagari;
    return '';
  }

  static TextStyle styleForLanguage({
    required String? languageCode,
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    final family = familyForLanguage(languageCode);
    if (family.isEmpty) {
      return GoogleFonts.poppins(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
    }
    return TextStyle(
      fontFamily: family,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextTheme textThemeForLanguage(String? languageCode, TextTheme base) {
    final family = familyForLanguage(languageCode);
    if (family.isEmpty) {
      return GoogleFonts.poppinsTextTheme(base);
    }
    return base.apply(fontFamily: family);
  }
}
