import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppColors {
  // Core Palette
  static const background = Color(0xFF0B1220);
  static const surface = Color(0xFF111827);
  static const surfaceElevated = Color(0xFF1A2535);
  static const surfaceHighlight = Color(0xFF1E2D42);

  // Accent
  static const accent = Color(0xFF2563EB);
  static const accentDark = Color(0xFF1D4ED8);
  static const accentLight = Color(0xFF60A5FA);
  static const accentGlow = Color(0x332563EB);

  // Status
  static const danger = Color(0xFFDC2626);
  static const dangerLight = Color(0xFFF87171);
  static const dangerGlow = Color(0x33DC2626);
  static const success = Color(0xFF16A34A);
  static const successLight = Color(0xFF4ADE80);
  static const warning = Color(0xFFD97706);
  static const warningLight = Color(0xFFFBBF24);

  // Text
  static const textPrimary = Color(0xFFF1F5F9);
  static const textSecondary = Color(0xFF94A3B8);
  static const textMuted = Color(0xFF64748B);

  // Borders
  static const border = Color(0x332563EB);
  static const borderSubtle = Color(0x1A2563EB);
  static const borderHighlight = Color(0x662563EB);

  // Priority Colors
  static const priorityCritical = Color(0xFFDC2626);
  static const priorityHigh = Color(0xFFD97706);
  static const priorityMedium = Color(0xFF2563EB);
  static const priorityLow = Color(0xFF16A34A);

  // Gradients
  static const List<Color> accentGradient = [accent, accentDark];
  static const List<Color> dangerGradient = [danger, Color(0xFF991B1B)];
  static const List<Color> successGradient = [success, Color(0xFF15803D)];
  static const List<Color> backgroundGradient = [Color(0xFF0D1E3D), background];
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        background: AppColors.background,
        surface: AppColors.surface,
        primary: AppColors.accent,
        secondary: AppColors.accentLight,
        error: AppColors.danger,
        onBackground: AppColors.textPrimary,
        onSurface: AppColors.textPrimary,
        onPrimary: Colors.white,
        outline: AppColors.border,
      ),
      fontFamily: 'Inter',
      textTheme: _buildTextTheme(),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          fontFamily: 'Rajdhani',
          letterSpacing: 1,
        ),
      ),
      cardTheme: CardTheme(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
        unselectedLabelStyle: TextStyle(fontSize: 10),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderSubtle,
        thickness: 1,
      ),
      dialogTheme: DialogTheme(
        backgroundColor: AppColors.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.surfaceElevated,
        contentTextStyle: TextStyle(color: AppColors.textPrimary),
        shape: StadiumBorder(),
        behavior: SnackBarBehavior.floating,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surfaceElevated,
        selectedColor: AppColors.accentGlow,
        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  static TextTheme _buildTextTheme() {
    return const TextTheme(
      displayLarge: TextStyle(
        fontSize: 42, fontWeight: FontWeight.w700,
        color: AppColors.textPrimary, fontFamily: 'Rajdhani', letterSpacing: 4,
      ),
      displayMedium: TextStyle(
        fontSize: 32, fontWeight: FontWeight.w700,
        color: AppColors.textPrimary, fontFamily: 'Rajdhani', letterSpacing: 2,
      ),
      displaySmall: TextStyle(
        fontSize: 24, fontWeight: FontWeight.w600,
        color: AppColors.textPrimary, fontFamily: 'Rajdhani', letterSpacing: 1,
      ),
      headlineLarge: TextStyle(
        fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary,
      ),
      titleSmall: TextStyle(
        fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary,
      ),
      bodyLarge: TextStyle(fontSize: 16, color: AppColors.textPrimary, height: 1.6),
      bodyMedium: TextStyle(fontSize: 14, color: AppColors.textPrimary, height: 1.5),
      bodySmall: TextStyle(fontSize: 12, color: AppColors.textSecondary),
      labelLarge: TextStyle(
        fontSize: 11, fontWeight: FontWeight.w600,
        color: AppColors.textSecondary, letterSpacing: 2,
      ),
      labelSmall: TextStyle(
        fontSize: 10, fontWeight: FontWeight.w500,
        color: AppColors.textMuted, letterSpacing: 1,
        fontFamily: 'ShareTechMono',
      ),
    );
  }
}

class AppTextStyles {
  static const monoSmall = TextStyle(
    fontFamily: 'ShareTechMono', fontSize: 10,
    color: AppColors.textMuted, letterSpacing: 1,
  );
  static const monoAccent = TextStyle(
    fontFamily: 'ShareTechMono', fontSize: 11,
    color: AppColors.accent, letterSpacing: 1.5,
  );
  static const monoDanger = TextStyle(
    fontFamily: 'ShareTechMono', fontSize: 11,
    color: AppColors.dangerLight, letterSpacing: 1.5,
  );
  static const rajdhaniHuge = TextStyle(
    fontFamily: 'Rajdhani', fontSize: 42,
    fontWeight: FontWeight.w700, letterSpacing: 6,
    color: AppColors.textPrimary,
  );
  static const rajdhaniBig = TextStyle(
    fontFamily: 'Rajdhani', fontSize: 28,
    fontWeight: FontWeight.w700, letterSpacing: 2,
    color: AppColors.textPrimary,
  );
  static const statNumber = TextStyle(
    fontFamily: 'Rajdhani', fontSize: 26,
    fontWeight: FontWeight.w700, color: AppColors.textPrimary,
  );
  static const sectionLabel = TextStyle(
    fontFamily: 'ShareTechMono', fontSize: 11,
    color: AppColors.textMuted, letterSpacing: 2.5,
  );
  static const badgeTag = TextStyle(
    fontFamily: 'ShareTechMono', fontSize: 11,
    color: AppColors.accent, letterSpacing: 1.5,
  );
  static const caseId = TextStyle(
    fontFamily: 'ShareTechMono', fontSize: 11,
    color: AppColors.accent, letterSpacing: 1,
  );
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const pagePadding = EdgeInsets.symmetric(horizontal: 24);
  static const cardPadding = EdgeInsets.all(16);
  static const sectionGap = SizedBox(height: 24);
  static const itemGap = SizedBox(height: 12);
}

class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const BorderRadius card = BorderRadius.all(Radius.circular(16));
  static const BorderRadius button = BorderRadius.all(Radius.circular(14));
  static const BorderRadius chip = BorderRadius.all(Radius.circular(8));
  static const BorderRadius circle = BorderRadius.all(Radius.circular(100));
}
