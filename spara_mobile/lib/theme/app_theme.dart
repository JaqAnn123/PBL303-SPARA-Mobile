import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(seedColor: AppColors.primary);
    final base = ThemeData(
      primaryColor: AppColors.primary,
      colorScheme: colorScheme,
      useMaterial3: true,
    );

    final poppinsRegular = GoogleFonts.poppins().fontFamily;
    final poppinsMedium =
        GoogleFonts.poppins(fontWeight: FontWeight.w500).fontFamily;
    final poppinsSemiBold =
        GoogleFonts.poppins(fontWeight: FontWeight.w600).fontFamily;
    final poppinsBold =
        GoogleFonts.poppins(fontWeight: FontWeight.w700).fontFamily;
    final poppinsExtraBold =
        GoogleFonts.poppins(fontWeight: FontWeight.w800).fontFamily;

    final poppinsFallback = <String>[?poppinsRegular];

    final appliedBase = base.textTheme.apply(
      fontFamily: poppinsRegular,
      fontFamilyFallback: poppinsFallback,
    );
    final textTheme = appliedBase.copyWith(
      displayLarge: appliedBase.displayLarge?.copyWith(
        fontFamily: poppinsExtraBold ?? poppinsRegular,
        fontFamilyFallback: poppinsFallback,
      ),
      headlineMedium: appliedBase.headlineMedium?.copyWith(
        fontFamily: poppinsBold ?? poppinsRegular,
        fontFamilyFallback: poppinsFallback,
      ),
      headlineSmall: appliedBase.headlineSmall?.copyWith(
        fontFamily: poppinsBold ?? poppinsRegular,
        fontFamilyFallback: poppinsFallback,
      ),
      titleLarge: appliedBase.titleLarge?.copyWith(
        fontFamily: poppinsBold ?? poppinsRegular,
        fontFamilyFallback: poppinsFallback,
      ),
      titleMedium: appliedBase.titleMedium?.copyWith(
        fontFamily: poppinsSemiBold ?? poppinsRegular,
        fontFamilyFallback: poppinsFallback,
      ),
      titleSmall: appliedBase.titleSmall?.copyWith(
        fontFamily: poppinsSemiBold ?? poppinsRegular,
        fontFamilyFallback: poppinsFallback,
      ),
      bodySmall: appliedBase.bodySmall?.copyWith(
        fontFamily: poppinsMedium ?? poppinsRegular,
        fontFamilyFallback: poppinsFallback,
      ),
      labelLarge: appliedBase.labelLarge?.copyWith(
        fontFamily: poppinsSemiBold ?? poppinsRegular,
        fontFamilyFallback: poppinsFallback,
      ),
      labelMedium: appliedBase.labelMedium?.copyWith(
        fontFamily: poppinsMedium ?? poppinsRegular,
        fontFamilyFallback: poppinsFallback,
      ),
      labelSmall: appliedBase.labelSmall?.copyWith(
        fontFamily: poppinsMedium ?? poppinsRegular,
        fontFamilyFallback: poppinsFallback,
      ),
    );

    final primaryTextTheme = base.primaryTextTheme.apply(
      fontFamily: poppinsRegular,
      fontFamilyFallback: poppinsFallback,
    );

    return ThemeData(
      primaryColor: AppColors.primary,
      colorScheme: colorScheme,
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.backgroundWhite,
      fontFamily: poppinsRegular,
      textTheme: textTheme,
      primaryTextTheme: primaryTextTheme,
      appBarTheme: base.appBarTheme.copyWith(
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: AppColors.textDark,
        ),
        toolbarTextStyle: textTheme.bodyMedium,
      ),
      dialogTheme: base.dialogTheme.copyWith(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleMedium?.copyWith(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: AppColors.textDark,
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          fontSize: 13.5,
          color: AppColors.textGrey,
        ),
      ),
      snackBarTheme: base.snackBarTheme.copyWith(
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: Colors.white,
          fontSize: 13,
        ),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: const Color(0xFF9BA6A5),
          fontSize: 13.5,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.textDark),
        errorStyle: textTheme.bodySmall?.copyWith(
          color: AppColors.error,
          fontSize: 12,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(textStyle: textTheme.labelLarge),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(textStyle: textTheme.labelLarge),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(textStyle: textTheme.labelLarge),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(textStyle: textTheme.labelLarge),
      ),
    );
  }
}
