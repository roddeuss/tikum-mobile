import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // Display
  static TextStyle displayLg(BuildContext context) => GoogleFonts.plusJakartaSans(
    textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, height: 32 / 24, letterSpacing: -0.02, color: AppColors.textPrimary),
  );
  static TextStyle displayMd(BuildContext context) => GoogleFonts.plusJakartaSans(
    textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 30 / 22, letterSpacing: -0.01, color: AppColors.textPrimary),
  );

  // Title
  static TextStyle titleLg(BuildContext context) => GoogleFonts.plusJakartaSans(
    textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 26 / 18, color: AppColors.textPrimary),
  );
  static TextStyle titleMd(BuildContext context) => GoogleFonts.plusJakartaSans(
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 24 / 16, color: AppColors.textPrimary),
  );

  // Body
  static TextStyle bodyLg(BuildContext context) => GoogleFonts.plusJakartaSans(
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400, height: 24 / 16, color: AppColors.textPrimary),
  );
  static TextStyle bodyMd(BuildContext context) => GoogleFonts.plusJakartaSans(
    textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 22 / 14, color: AppColors.textPrimary),
  );

  // Label
  static TextStyle labelLg(BuildContext context) => GoogleFonts.plusJakartaSans(
    textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 20 / 14, color: AppColors.textPrimary),
  );
  static TextStyle labelMd(BuildContext context) => GoogleFonts.plusJakartaSans(
    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, height: 18 / 12, color: AppColors.textSecondary),
  );
  static TextStyle labelSm(BuildContext context) => GoogleFonts.plusJakartaSans(
    textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, height: 16 / 11, letterSpacing: 0.05, color: AppColors.textSecondary),
  );

  // Quick-access static styles
  static TextStyle displayLgRaw = GoogleFonts.plusJakartaSans(fontSize: 24, fontWeight: FontWeight.w700, height: 1.3, letterSpacing: -0.02, color: AppColors.textPrimary);
  static TextStyle titleLgRaw = GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w600, height: 1.4, color: AppColors.textPrimary);
  static TextStyle titleMdRaw = GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w600, height: 1.5, color: AppColors.textPrimary);
  static TextStyle bodyMdRaw = GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w400, height: 1.5, color: AppColors.textPrimary);
  static TextStyle bodySmRaw = GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w400, height: 1.5, color: AppColors.textSecondary);
  static TextStyle labelLgRaw = GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, height: 1.4, color: AppColors.textPrimary);
  static TextStyle labelMdRaw = GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w500, height: 1.5, color: AppColors.textSecondary);
  static TextStyle labelSmRaw = GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, height: 1.4, letterSpacing: 0.05, color: AppColors.textSecondary);
}
