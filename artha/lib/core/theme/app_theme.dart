import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ArthaColors {
  // Primary — Sage Green
  static const sage = Color(0xFF7C9E8C);
  static const sageLight = Color(0xFFA8C4B4);
  static const sageDim = Color(0xFFE8F0EC);
  static const sageDark = Color(0xFF5A7A6A);

  // Accent — Warm Gold
  static const gold = Color(0xFFC9A84C);
  static const goldLight = Color(0xFFF5EDD4);

  // Alert — Soft Coral
  static const coral = Color(0xFFE8836A);
  static const coralLight = Color(0xFFFCF0EC);

  // Ink / Text
  static const ink = Color(0xFF1A1F2E);
  static const ink60 = Color(0xFF6B7280);
  static const ink30 = Color(0xFFC4C8D0);

  // Backgrounds
  static const cream = Color(0xFFFAF9F6);
  static const surface = Color(0xFFF2F4F7);
  static const card = Colors.white;

  // Dark header
  static const darkBg = Color(0xFF1A1F2E);
  static const darkBg2 = Color(0xFF243344);

  // Border
  static const border = Color(0x11000000);
}

class ArthaTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.light(
        primary: ArthaColors.sage,
        secondary: ArthaColors.gold,
        surface: ArthaColors.surface,
        onPrimary: Colors.white,
        onSurface: ArthaColors.ink,
        error: ArthaColors.coral,
      ),
      scaffoldBackgroundColor: ArthaColors.surface,
      textTheme: _buildTextTheme(),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: ArthaColors.sage,
        unselectedItemColor: ArthaColors.ink30,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      cardTheme: CardTheme(
        color: ArthaColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ArthaColors.cream,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: ArthaColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: ArthaColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: ArthaColors.sage, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ArthaColors.sage,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }

  static TextTheme _buildTextTheme() {
    return TextTheme(
      displayLarge: GoogleFonts.dmSerifDisplay(
        fontSize: 48,
        fontWeight: FontWeight.normal,
        color: ArthaColors.ink,
        letterSpacing: -1,
      ),
      displayMedium: GoogleFonts.dmSerifDisplay(
        fontSize: 36,
        fontWeight: FontWeight.normal,
        color: ArthaColors.ink,
        letterSpacing: -0.5,
      ),
      displaySmall: GoogleFonts.dmSerifDisplay(
        fontSize: 28,
        fontWeight: FontWeight.normal,
        color: ArthaColors.ink,
      ),
      headlineLarge: GoogleFonts.plusJakartaSans(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: ArthaColors.ink,
        letterSpacing: -0.3,
      ),
      headlineMedium: GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: ArthaColors.ink,
      ),
      headlineSmall: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: ArthaColors.ink,
      ),
      titleLarge: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: ArthaColors.ink,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: ArthaColors.ink,
      ),
      titleSmall: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: ArthaColors.ink60,
        letterSpacing: 0.3,
      ),
      bodyLarge: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: ArthaColors.ink,
        height: 1.6,
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: ArthaColors.ink,
        height: 1.5,
      ),
      bodySmall: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: ArthaColors.ink60,
        height: 1.4,
      ),
      labelLarge: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
        color: ArthaColors.ink60,
      ),
      labelSmall: GoogleFonts.plusJakartaSans(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: ArthaColors.ink60,
      ),
    );
  }
}

// Spacing constants
class ArthaSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
}

// Border radius constants
class ArthaRadius {
  static const sm = BorderRadius.all(Radius.circular(12));
  static const md = BorderRadius.all(Radius.circular(16));
  static const lg = BorderRadius.all(Radius.circular(20));
  static const xl = BorderRadius.all(Radius.circular(28));
  static const full = BorderRadius.all(Radius.circular(100));
}

// Shadow tokens
class ArthaShadows {
  static List<BoxShadow> get sm => [
    BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 4, offset: const Offset(0, 1)),
    BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 2)),
  ];

  static List<BoxShadow> get md => [
    BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, 4)),
    BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4, offset: const Offset(0, 1)),
  ];

  static List<BoxShadow> get lg => [
    BoxShadow(color: Colors.black.withOpacity(0.10), blurRadius: 32, offset: const Offset(0, 8)),
    BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2)),
  ];
}
