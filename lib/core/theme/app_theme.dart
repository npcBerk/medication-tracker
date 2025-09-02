import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Uygulamanın renk paleti sabitleri (@src ile hizalı)
class AppPalette {
  // Light
  static const Color primaryLight = Color(0xFF030213);
  static const Color onPrimaryLight = Colors.white;
  static const Color backgroundLight = Colors.white;
  static const Color onBackgroundLight = Color(0xFF202022);
  static const Color surfaceLight = Colors.white;
  static const Color onSurfaceLight = Color(0xFF202022);
  static const Color surfaceVariantLight = Color(0xFFF3F3F5);
  static const Color secondaryLight = Color(0xFFECECF0); // açık gri
  static const Color secondaryContainerLight = Color(0xFFE9EBEF);
  static const Color outlineLight = Color(0x1A000000); // ince sınır
  static const Color errorLight = Color(0xFFD4183D);

  // Dark
  static const Color primaryDark = Colors.white;
  static const Color onPrimaryDark = Color(0xFF202022);
  static const Color backgroundDark = Color(0xFF242424);
  static const Color onBackgroundDark = Color(0xFFEFEFEF);
  static const Color surfaceDark = Color(0xFF242424);
  static const Color onSurfaceDark = Color(0xFFEFEFEF);
  static const Color surfaceVariantDark = Color(0xFF444444);
  static const Color secondaryDark = Color(0xFF454545);
  static const Color outlineDark = Color(0xFF444444);
  static const Color errorDark = Color(0xFF913144);
}

/// Tasarım token'ları (radius ve spacing)
class AppTokens {
  static const double radiusXs = 2;
  static const double radiusSm = 6;
  static const double radiusMd = 8;
  static const double radiusLg = 10;

  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 12;
  static const double spaceLg = 16;
}

/// Tüm ThemeData yapılandırmaları
class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        fontFamily: GoogleFonts.inter().fontFamily,
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: AppPalette.primaryLight,
          onPrimary: AppPalette.onPrimaryLight,
          secondary: AppPalette.secondaryLight,
          onSecondary: AppPalette.onPrimaryLight, // açık zemin -> koyu yazı
          error: AppPalette.errorLight,
          onError: Colors.white,
          background: AppPalette.backgroundLight,
          onBackground: AppPalette.onBackgroundLight,
          surface: AppPalette.surfaceLight,
          onSurface: AppPalette.onSurfaceLight,
          surfaceVariant: AppPalette.surfaceVariantLight,
          outline: AppPalette.outlineLight,
          shadow: Colors.black,
          primaryContainer: AppPalette.primaryLight,
          onPrimaryContainer: Colors.white,
          secondaryContainer: AppPalette.secondaryContainerLight,
          onSecondaryContainer: AppPalette.onPrimaryLight,
          tertiary: AppPalette.secondaryLight,
          onTertiary: AppPalette.onPrimaryLight,
          tertiaryContainer: AppPalette.secondaryContainerLight,
          onTertiaryContainer: AppPalette.onPrimaryLight,
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: AppPalette.surfaceLight,
          foregroundColor: AppPalette.onSurfaceLight,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: AppPalette.outlineLight),
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: ButtonStyle(
            backgroundColor: const MaterialStatePropertyAll(AppPalette.primaryLight),
            foregroundColor: const MaterialStatePropertyAll(Colors.white),
            padding: const MaterialStatePropertyAll(
              EdgeInsets.symmetric(horizontal: AppTokens.spaceLg, vertical: AppTokens.spaceSm + 2),
            ),
            shape: MaterialStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.radiusMd)),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: ButtonStyle(
            foregroundColor: const MaterialStatePropertyAll(AppPalette.primaryLight),
            side: const MaterialStatePropertyAll(BorderSide(color: AppPalette.outlineLight)),
            shape: MaterialStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.radiusMd)),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppPalette.surfaceVariantLight,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
            borderSide: const BorderSide(color: AppPalette.primaryLight, width: 1),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceMd, vertical: AppTokens.spaceMd),
        ),
        dividerTheme: const DividerThemeData(color: AppPalette.outlineLight),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppPalette.surfaceLight,
          selectedItemColor: AppPalette.primaryLight,
          unselectedItemColor: Color(0x99000000),
          type: BottomNavigationBarType.fixed,
        ),
        switchTheme: SwitchThemeData(
          trackColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return AppPalette.primaryLight;
            }
            return const Color(0xFFCBCED4);
          }),
          thumbColor: MaterialStateProperty.resolveWith((states) => Colors.white),
        ),
        radioTheme: RadioThemeData(
          fillColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return AppPalette.primaryLight;
            }
            return const Color(0x99000000);
          }),
        ),
        checkboxTheme: CheckboxThemeData(
          fillColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return AppPalette.primaryLight;
            }
            return Colors.white;
          }),
          side: const BorderSide(color: AppPalette.outlineLight),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          bodyLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
          bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
          bodySmall: TextStyle(fontSize: 12),
          labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: AppPalette.surfaceVariantLight,
          side: const BorderSide(color: AppPalette.outlineLight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          ),
          labelStyle: const TextStyle(fontSize: 12),
          secondaryLabelStyle: const TextStyle(fontSize: 12),
          secondarySelectedColor: AppPalette.primaryLight,
          selectedColor: AppPalette.secondaryLight,
          disabledColor: AppPalette.surfaceVariantLight,
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceSm, vertical: AppTokens.spaceXs),
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: AppPalette.onSurfaceLight,
          contentTextStyle: TextStyle(color: Colors.white),
          behavior: SnackBarBehavior.floating,
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: AppPalette.surfaceLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
            side: const BorderSide(color: AppPalette.outlineLight),
          ),
        ),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        fontFamily: GoogleFonts.inter().fontFamily,
        colorScheme: const ColorScheme(
          brightness: Brightness.dark,
          primary: AppPalette.primaryDark,
          onPrimary: AppPalette.onPrimaryDark,
          secondary: AppPalette.secondaryDark,
          onSecondary: Colors.white,
          error: AppPalette.errorDark,
          onError: Color(0xFFA34B53),
          background: AppPalette.backgroundDark,
          onBackground: AppPalette.onBackgroundDark,
          surface: AppPalette.surfaceDark,
          onSurface: AppPalette.onSurfaceDark,
          surfaceVariant: AppPalette.surfaceVariantDark,
          outline: AppPalette.outlineDark,
          shadow: Colors.black,
          primaryContainer: AppPalette.primaryDark,
          onPrimaryContainer: AppPalette.onPrimaryDark,
          secondaryContainer: Color(0xFF303030),
          onSecondaryContainer: AppPalette.onBackgroundDark,
          tertiary: AppPalette.surfaceVariantDark,
          onTertiary: AppPalette.onBackgroundDark,
          tertiaryContainer: Color(0xFF303030),
          onTertiaryContainer: AppPalette.onBackgroundDark,
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: AppPalette.surfaceDark,
          foregroundColor: AppPalette.onSurfaceDark,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: AppPalette.outlineDark),
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: ButtonStyle(
            backgroundColor: const MaterialStatePropertyAll(AppPalette.primaryDark),
            foregroundColor: const MaterialStatePropertyAll(AppPalette.onPrimaryDark),
            padding: const MaterialStatePropertyAll(
              EdgeInsets.symmetric(horizontal: AppTokens.spaceLg, vertical: AppTokens.spaceSm + 2),
            ),
            shape: MaterialStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.radiusMd)),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: ButtonStyle(
            foregroundColor: const MaterialStatePropertyAll(Colors.white),
            side: const MaterialStatePropertyAll(BorderSide(color: AppPalette.outlineDark)),
            shape: MaterialStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.radiusMd)),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF303030),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
            borderSide: const BorderSide(color: Colors.white, width: 1),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceMd, vertical: AppTokens.spaceMd),
        ),
        dividerTheme: const DividerThemeData(color: AppPalette.outlineDark),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppPalette.surfaceDark,
          selectedItemColor: Colors.white,
          unselectedItemColor: Color(0x99FFFFFF),
          type: BottomNavigationBarType.fixed,
        ),
        switchTheme: SwitchThemeData(
          trackColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return Colors.white;
            }
            return const Color(0xFF6E6E6E);
          }),
          thumbColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return AppPalette.onPrimaryDark;
            }
            return AppPalette.onBackgroundDark;
          }),
        ),
        radioTheme: RadioThemeData(
          fillColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return Colors.white;
            }
            return const Color(0x99FFFFFF);
          }),
        ),
        checkboxTheme: CheckboxThemeData(
          fillColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return Colors.white;
            }
            return AppPalette.surfaceDark;
          }),
          side: const BorderSide(color: AppPalette.outlineDark),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          bodyLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
          bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
          bodySmall: TextStyle(fontSize: 12),
          labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: AppPalette.surfaceVariantDark,
          side: const BorderSide(color: AppPalette.outlineDark),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          ),
          labelStyle: const TextStyle(fontSize: 12, color: AppPalette.onSurfaceDark),
          secondaryLabelStyle: const TextStyle(fontSize: 12, color: AppPalette.onSurfaceDark),
          secondarySelectedColor: Colors.white,
          selectedColor: AppPalette.secondaryDark,
          disabledColor: AppPalette.surfaceVariantDark,
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceSm, vertical: AppTokens.spaceXs),
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: Colors.white,
          contentTextStyle: TextStyle(color: AppPalette.onPrimaryDark),
          behavior: SnackBarBehavior.floating,
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: AppPalette.surfaceDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusLg),
            side: const BorderSide(color: AppPalette.outlineDark),
          ),
        ),
      );
}


