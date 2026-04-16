import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

class AppTypography {
  static bool useGoogleFonts = true;

  static TextStyle _getInter({
    required double fontSize,
    required FontWeight fontWeight,
    double? letterSpacing,
    double? height,
    required Color color,
  }) {
    if (!useGoogleFonts) {
      return TextStyle(
        fontFamily: 'Roboto', // Standard fallback
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: letterSpacing,
        height: height,
        color: color,
      );
    }
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      height: height,
      color: color,
    );
  }

  static TextStyle get display => _getInter(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.5,
        color: AppColors.textPrimary,
      );

  static TextStyle get header => _getInter(
        fontSize: 20,
        fontWeight: FontWeight.w600, // Semi-bold
        color: AppColors.textPrimary,
      );

  static TextStyle get body => _getInter(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        height: 1.5,
        color: AppColors.textPrimary,
      );

  static TextStyle get muted => _getInter(
        fontSize: 14,
        fontWeight: FontWeight.w500, // Medium
        color: AppColors.textSecondary,
      );
}
