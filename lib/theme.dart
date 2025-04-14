import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

final colorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFFFF520D),
  onPrimary: Color(0xFFFFFFFF),
  secondary: Color(0xFFFEA82F),
  onSecondary: Colors.black87,
  tertiary: Color(0xFFFFC288),
  onTertiary: Colors.black,
  surface: Color(0xFFFFFFFF),
  onSurface: Colors.black54,
  error: Colors.redAccent,
  onError: Colors.white70,
);

final themeData = ThemeData(
  useMaterial3: true,
  colorScheme: colorScheme,
  textTheme: TextTheme(
    headlineLarge: GoogleFonts.gabriela(
      fontSize: 50.sp,
      fontWeight: FontWeight.w700,
      color: colorScheme.onPrimary,
    ),
    headlineMedium: GoogleFonts.emilysCandy(
      fontSize: 50.sp,
      fontWeight: FontWeight.w700,
      color: colorScheme.primary,
    ),
    headlineSmall: GoogleFonts.arvo(
      fontSize: 35.sp,
      fontWeight: FontWeight.w600,
      color: colorScheme.onPrimary,
    ),
    titleLarge: GoogleFonts.roboto(
      fontSize: 80.sp,
      fontWeight: FontWeight.w700,
      color: colorScheme.primary,
    ),
    titleMedium: GoogleFonts.roboto(
      fontSize: 40.sp,
      fontWeight: FontWeight.w700,
      color: colorScheme.onSecondary,
    ),
    bodyMedium: GoogleFonts.roboto(
      fontSize: 15.sp,
      fontWeight: FontWeight.w500,
      color: colorScheme.onSecondary,
    ),
    bodySmall: GoogleFonts.roboto(
      fontSize: 14.sp,
      fontWeight: FontWeight.w500,
    ),
    labelMedium: GoogleFonts.roboto(
      fontSize: 35.sp,
      fontWeight: FontWeight.w700,
      color: Colors.black54,
    ),
    labelSmall: GoogleFonts.roboto(
      fontSize: 30.sp,
      fontWeight: FontWeight.w700,
      color: Colors.black54,
    ),
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: colorScheme.primary,
    foregroundColor: colorScheme.onPrimary,
    titleTextStyle: GoogleFonts.roboto(
      fontSize: 18.sp,
      fontWeight: FontWeight.bold,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.r)),
      padding: EdgeInsets.symmetric(vertical: 40.h, horizontal: 100.w),
      iconSize: 50.h,
      iconColor: colorScheme.onPrimary,
      textStyle: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 45.sp,
      ),
    ),
  ),
);
