import 'package:flutter/material.dart';
import '../../theme/typography.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';

/// Typography widget components following design system
/// Wrappers around AppTypography for easy usage

/// H1 Text Widget
class AppH1Text extends StatelessWidget {
  final String text;
  final Color? color;
  final FontWeight? fontWeight;
  final TextAlign? textAlign;

  const AppH1Text({
    super.key,
    required this.text,
    this.color,
    this.fontWeight,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.displayXL(
        color: color,
        fontWeight: fontWeight,
      ),
      textAlign: textAlign,
    );
  }
}

/// H4 Text Widget
class AppH4Text extends StatelessWidget {
  final String text;
  final Color? color;
  final FontWeight? fontWeight;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const AppH4Text({
    super.key,
    required this.text,
    this.color,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.titleL(
        color: color,
        fontWeight: fontWeight,
      ),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

/// Body Text Widget
class AppBodyText extends StatelessWidget {
  final String text;
  final Color? color;
  final FontWeight? fontWeight;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const AppBodyText({
    super.key,
    required this.text,
    this.color,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.bodyM(
        color: color,
        fontWeight: fontWeight,
      ),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

/// Caption Text Widget
class AppCaptionText extends StatelessWidget {
  final String text;
  final Color? color;
  final FontWeight? fontWeight;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const AppCaptionText({
    super.key,
    required this.text,
    this.color,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.caption(
        color: color,
        fontWeight: fontWeight,
      ),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

/// Example usage widget
class AppTextExample extends StatelessWidget {
  const AppTextExample({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Typography Examples')),
      body: SingleChildScrollView(
        padding: AppSpacing.all(AppSpacing.space_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppH1Text(text: 'Heading 1'),
            SizedBox(height: 16),
            AppH4Text(text: 'Heading 4'),
            SizedBox(height: 16),
            AppBodyText(text: 'Body text - This is regular body text'),
            SizedBox(height: 16),
            AppCaptionText(text: 'Caption text - This is caption text'),
            SizedBox(height: 32),
            AppBodyText(
              text: 'Colored text',
              color: AppColors.primary500,
            ),
            SizedBox(height: 16),
            AppBodyText(
              text: 'Bold text',
              fontWeight: AppTypography.bold,
            ),
            SizedBox(height: 16),
            AppBodyText(
              text: 'This is a very long text that will be truncated when it exceeds the maximum number of lines allowed in the text widget.',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

