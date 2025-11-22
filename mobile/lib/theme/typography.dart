import 'package:flutter/material.dart';
import 'colors.dart';

/// Typography tokens following Scoova Design System v2.5
/// Font: System stack (SF Pro iOS, Roboto Android) with Inter fallback
/// Tokens: DisplayXL, TitleL, BodyM, Caption
class AppTypography {
  AppTypography._();

  // Design System v2.5 Typography Tokens
  // DisplayXL: 700 / 32-48 / Hero
  static const double displayXLSize = 32.0; // Base size, responsive up to 48
  static const double displayXLLineHeight = 1.25; // 40/32
  
  // TitleL: 600 / 22-28 / Headers
  static const double titleLSize = 22.0; // Base size, responsive up to 28
  static const double titleLLineHeight = 1.4; // ~31/22
  
  // BodyM: 400 / 14-16 / Paragraph
  static const double bodyMSize = 14.0; // Base size, responsive up to 16
  static const double bodyMLineHeight = 1.5; // 21/14
  
  // Caption: 500 / 12-13 / Labels
  static const double captionSize = 12.0; // Base size, responsive up to 13
  static const double captionLineHeight = 1.33; // 16/12

  // Font weights
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  // Legacy support (backward compatibility)
  static const double h1Size = displayXLSize;
  static const double h2Size = 28.0;
  static const double h3Size = 24.0;
  static const double h4Size = titleLSize;
  static const double bodySize = 16.0; // Legacy, use bodyM for new code
  static const double buttonSize = 14.0; // Button labels
  static const double inputSize = 16.0; // Input text
  static const double captionSizeLegacy = captionSize;

  // Legacy line heights
  static const double h1LineHeight = displayXLLineHeight;
  static const double h4LineHeight = titleLLineHeight;
  static const double bodyLineHeight = bodyMLineHeight;
  static const double captionLineHeightLegacy = captionLineHeight;
  static const double buttonLineHeight = 1.43; // 20/14

  /// DisplayXL - Hero text (700 / 32-48)
  /// Use for page titles and hero sections
  static TextStyle displayXL({
    Color? color,
    FontWeight? fontWeight,
    double? fontSize, // Allow responsive scaling up to 48
  }) {
    return TextStyle(
      fontSize: fontSize ?? displayXLSize,
      fontWeight: fontWeight ?? bold,
      height: displayXLLineHeight,
      color: color ?? AppColors.textPrimary,
      letterSpacing: -0.5,
    );
  }

  /// TitleL - Headers (600 / 22-28)
  /// Use for section headers and card titles
  static TextStyle titleL({
    Color? color,
    FontWeight? fontWeight,
    double? fontSize, // Allow responsive scaling up to 28
  }) {
    return TextStyle(
      fontSize: fontSize ?? titleLSize,
      fontWeight: fontWeight ?? semiBold,
      height: titleLLineHeight,
      color: color ?? AppColors.textPrimary,
      letterSpacing: 0,
    );
  }

  /// BodyM - Paragraph text (400 / 14-16)
  /// Use for body text and paragraphs
  static TextStyle bodyM({
    Color? color,
    FontWeight? fontWeight,
    double? fontSize, // Allow responsive scaling up to 16
  }) {
    return TextStyle(
      fontSize: fontSize ?? bodyMSize,
      fontWeight: fontWeight ?? regular,
      height: bodyMLineHeight,
      color: color ?? AppColors.textPrimary,
      letterSpacing: 0,
    );
  }

  /// Caption - Labels (500 / 12-13)
  /// Use for metadata, labels, and secondary text
  static TextStyle caption({
    Color? color,
    FontWeight? fontWeight,
    double? fontSize, // Allow responsive scaling up to 13
  }) {
    return TextStyle(
      fontSize: fontSize ?? captionSize,
      fontWeight: fontWeight ?? medium,
      height: captionLineHeight,
      color: color ?? AppColors.neutral500,
      letterSpacing: 0,
    );
  }

  // Legacy methods (backward compatibility)
  /// H1 - Page titles (maps to DisplayXL)
  static TextStyle h1({
    Color? color,
    FontWeight? fontWeight,
  }) {
    return displayXL(color: color, fontWeight: fontWeight);
  }

  /// H4 - Card titles (maps to TitleL)
  static TextStyle h4({
    Color? color,
    FontWeight? fontWeight,
  }) {
    return titleL(color: color, fontWeight: fontWeight);
  }

  /// Body - Body text (maps to BodyM)
  static TextStyle body({
    Color? color,
    FontWeight? fontWeight,
  }) {
    return bodyM(color: color, fontWeight: fontWeight);
  }

  /// Button - Button labels
  static TextStyle button({
    Color? color,
    FontWeight? fontWeight,
  }) {
    return TextStyle(
      fontSize: buttonSize,
      fontWeight: fontWeight ?? semiBold,
      height: buttonLineHeight,
      color: color ?? AppColors.neutral0,
      letterSpacing: 0.5,
    );
  }

  /// Input - Input text
  static TextStyle input({
    Color? color,
    FontWeight? fontWeight,
  }) {
    return TextStyle(
      fontSize: inputSize,
      fontWeight: fontWeight ?? regular,
      height: bodyMLineHeight,
      color: color ?? AppColors.textPrimary,
      letterSpacing: 0,
    );
  }
}

