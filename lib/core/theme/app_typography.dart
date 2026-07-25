import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color _textPrimary(BuildContext context) =>
      _isDark(context) ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

  static Color _textSecondary(BuildContext context) =>
      _isDark(context) ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

  static TextStyle display(BuildContext context, {Color? color}) {
    return GoogleFonts.outfit(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      color: color ?? _textPrimary(context),
      height: 1.15,
    );
  }

  static TextStyle headline(BuildContext context, {Color? color}) {
    return GoogleFonts.outfit(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.3,
      color: color ?? _textPrimary(context),
    );
  }

  static TextStyle title(BuildContext context, {Color? color}) {
    return GoogleFonts.outfit(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: color ?? _textPrimary(context),
    );
  }

  static TextStyle body(BuildContext context, {Color? color}) {
    return GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: color ?? _textPrimary(context),
      height: 1.45,
    );
  }

  static TextStyle bodyMedium(BuildContext context, {Color? color}) {
    return GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: color ?? _textPrimary(context),
      height: 1.45,
    );
  }

  static TextStyle caption(BuildContext context, {Color? color}) {
    return GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: color ?? _textSecondary(context),
    );
  }

  static TextStyle label(BuildContext context, {Color? color}) {
    return GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: color ?? _textSecondary(context),
    );
  }

  static TextStyle overline(BuildContext context, {Color? color}) {
    return GoogleFonts.inter(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.4,
      color: color ?? AppColors.primaryBlue,
    );
  }
}
