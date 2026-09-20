import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';

const String _cloverLogoSvgRaw = '''
<svg viewBox="0 0 600 600" fill="none" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <radialGradient id="logoGrad" cx="0.5" cy="0.5" r="0.5" fx="0.5" fy="0.5">
      <stop offset="0%" stop-color="#19C37D" stop-opacity="0.25"/>
      <stop offset="100%" stop-color="#10B981" stop-opacity="0.05"/>
    </radialGradient>
  </defs>
  <g transform="rotate(45 300 300)">
    <path d="M 300 300 C 365 170, 475 150, 495 255 C 505 345, 420 375, 300 300" fill="url(#logoGrad)" stroke="#19C37D" stroke-width="8" stroke-opacity="0.9"/>
    <path d="M 300 300 Q 410 258 485 300" stroke="#10B981" stroke-width="6" stroke-opacity="0.6"/>
    <circle cx="495" cy="255" r="12" fill="#047857" stroke="#19C37D" stroke-width="5"/>
    <circle cx="495" cy="255" r="5" fill="#ffffff"/>
  </g>
  <g transform="rotate(135 300 300)">
    <path d="M 300 300 C 365 170, 475 150, 495 255 C 505 345, 420 375, 300 300" fill="url(#logoGrad)" stroke="#19C37D" stroke-width="8" stroke-opacity="0.9"/>
    <path d="M 300 300 Q 410 258 485 300" stroke="#10B981" stroke-width="6" stroke-opacity="0.6"/>
    <circle cx="495" cy="255" r="12" fill="#047857" stroke="#19C37D" stroke-width="5"/>
    <circle cx="495" cy="255" r="5" fill="#ffffff"/>
  </g>
  <g transform="rotate(225 300 300)">
    <path d="M 300 300 C 365 170, 475 150, 495 255 C 505 345, 420 375, 300 300" fill="url(#logoGrad)" stroke="#19C37D" stroke-width="8" stroke-opacity="0.9"/>
    <path d="M 300 300 Q 410 258 485 300" stroke="#10B981" stroke-width="6" stroke-opacity="0.6"/>
    <circle cx="495" cy="255" r="12" fill="#047857" stroke="#19C37D" stroke-width="5"/>
    <circle cx="495" cy="255" r="5" fill="#ffffff"/>
  </g>
  <g transform="rotate(315 300 300)">
    <path d="M 300 300 C 365 170, 475 150, 495 255 C 505 345, 420 375, 300 300" fill="url(#logoGrad)" stroke="#19C37D" stroke-width="8" stroke-opacity="0.9"/>
    <path d="M 300 300 Q 410 258 485 300" stroke="#10B981" stroke-width="6" stroke-opacity="0.6"/>
    <circle cx="495" cy="255" r="12" fill="#047857" stroke="#19C37D" stroke-width="5"/>
    <circle cx="495" cy="255" r="5" fill="#ffffff"/>
  </g>
  <circle cx="300" cy="300" r="32" fill="#ffffff" stroke="#19C37D" stroke-width="8"/>
  <circle cx="300" cy="300" r="18" fill="#10B981"/>
  <circle cx="300" cy="300" r="8" fill="#ffffff"/>
</svg>
''';

/// Standalone SVG Clover Logo matching the Web platform
class CloverLogo extends StatelessWidget {
  final double size;

  const CloverLogo({
    super.key,
    this.size = 28.0,
  });

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      _cloverLogoSvgRaw,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}

/// Brand Component: Clover Logo + Stylized "Clover" (Green) "Note" (Black/White)
class CloverBrand extends StatelessWidget {
  final double logoSize;
  final double fontSize;
  final double spacing;
  final bool showLogo;
  final bool isVertical;
  final Color? noteColor;

  const CloverBrand({
    super.key,
    this.logoSize = 28.0,
    this.fontSize = 24.0,
    this.spacing = 8.0,
    this.showLogo = true,
    this.isVertical = false,
    this.noteColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolvedNoteColor = noteColor ?? (isDark ? AppColors.pureWhite : AppColors.pureBlack);

    final textWidget = Text.rich(
      TextSpan(
        children: [
          const TextSpan(
            text: 'Clover',
            style: TextStyle(
              color: AppColors.brandPrimary, // #19C37D (Green)
            ),
          ),
          TextSpan(
            text: 'Note',
            style: TextStyle(
              color: resolvedNoteColor, // Black (or white in dark theme)
            ),
          ),
        ],
      ),
      style: GoogleFonts.outfit(
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.025 * fontSize,
      ),
    );

    if (!showLogo) {
      return textWidget;
    }

    if (isVertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CloverLogo(size: logoSize),
          SizedBox(height: spacing),
          textWidget,
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CloverLogo(size: logoSize),
        SizedBox(width: spacing),
        textWidget,
      ],
    );
  }
}
