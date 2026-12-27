import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'responsive_helper.dart';

/// Tipografi bersama untuk seluruh app MauNyuci.
///
/// - [inter] adalah pintu utama pemakaian font Inter.
/// - Getter `fInter*` memakai [R.sp], jadi WAJIB dipanggil setelah
///   `R.init(context)`.
/// - [interTextTheme] sengaja tidak memakai [R] karena dipanggil saat
///   menyusun `ThemeData`, sebelum context tersedia.
class AppFonts {
  AppFonts._();

  static TextStyle inter({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
    TextDecoration? decoration,
  }) {
    final style = GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontStyle: fontStyle,
    );
    return decoration == null ? style : style.copyWith(decoration: decoration);
  }

  /// Untuk `ThemeData.textTheme`. Tidak memakai [R] (lihat dokumentasi class).
  static TextTheme interTextTheme([TextTheme? textTheme]) =>
      GoogleFonts.interTextTheme(textTheme);

  // Headings
  static TextStyle get fInterHeading6Semibold =>
      inter(fontSize: R.sp(20), fontWeight: FontWeight.w600);

  // Subheading
  static TextStyle get fInterSubheadingRegular =>
      inter(fontSize: R.sp(18), fontWeight: FontWeight.w400);
  static TextStyle get fInterSubheadingMedium =>
      inter(fontSize: R.sp(18), fontWeight: FontWeight.w500);
  static TextStyle get fInterSubheadingSemibold =>
      inter(fontSize: R.sp(18), fontWeight: FontWeight.w600);

  // Body
  static TextStyle get fInterBodyRegular =>
      inter(fontSize: R.sp(16), fontWeight: FontWeight.w400);
  static TextStyle get fInterBodyMedium =>
      inter(fontSize: R.sp(16), fontWeight: FontWeight.w500);
  static TextStyle get fInterBodySemibold =>
      inter(fontSize: R.sp(16), fontWeight: FontWeight.w600);

  // Body Small
  static TextStyle get fInterBodySmallRegular =>
      inter(fontSize: R.sp(14), fontWeight: FontWeight.w400);
  static TextStyle get fInterBodySmallMedium =>
      inter(fontSize: R.sp(14), fontWeight: FontWeight.w500);
  static TextStyle get fInterBodySmallSemibold =>
      inter(fontSize: R.sp(14), fontWeight: FontWeight.w600);

  // Status
  static TextStyle get fInterStatusRegular =>
      inter(fontSize: R.sp(10), fontWeight: FontWeight.w400);
  static TextStyle get fInterStatusSemibold =>
      inter(fontSize: R.sp(10), fontWeight: FontWeight.w600);

  // Caption
  static TextStyle get fInterCaptionLight =>
      inter(fontSize: R.sp(12), fontWeight: FontWeight.w300);
  static TextStyle get fInterCaptionRegular =>
      inter(fontSize: R.sp(12), fontWeight: FontWeight.w400);
  static TextStyle get fInterCaptionMedium =>
      inter(fontSize: R.sp(12), fontWeight: FontWeight.w500);
}
