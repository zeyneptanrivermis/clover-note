import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../../../../../core/theme/theme_tokens.dart';

enum AppButtonStyle { primary, secondary, outline, danger }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final double? width;
  final double height;
  final AppButtonStyle style;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.width,
    this.height = 56,
    this.style = AppButtonStyle.primary,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: ThemeTokens.borderRadiusFull,
          gradient: style == AppButtonStyle.primary ? AppColors.brandGradient : null,
          color: _getBgColor(isDark),
          boxShadow: style == AppButtonStyle.primary ? [
            BoxShadow(
              color: AppColors.brandPrimary.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ] : null,
          border: style == AppButtonStyle.outline ? Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ) : null,
        ),
        child: ElevatedButton(
          onPressed: (isLoading || onPressed == null) ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.transparent,
            shadowColor: AppColors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: ThemeTokens.borderRadiusFull,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      text,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _getTextColor(isDark),
                        letterSpacing: 0.5,
                      ),
                    ),
                    if (icon != null) ...[
                      const SizedBox(width: 8),
                      Icon(icon, color: _getTextColor(isDark), size: 18),
                    ],
                  ],
                ),
        ),
      ),
    );
  }

  Color? _getBgColor(bool isDark) {
    switch (style) {
      case AppButtonStyle.primary:
        return null; // Uses gradient
      case AppButtonStyle.secondary:
        return isDark ? AppColors.n800 : AppColors.n100;
      case AppButtonStyle.outline:
        return AppColors.transparent;
      case AppButtonStyle.danger:
        return AppColors.errorPrimary;
    }
  }

  Color _getTextColor(bool isDark) {
    if (onPressed == null) return AppColors.n500;
    switch (style) {
      case AppButtonStyle.primary:
      case AppButtonStyle.danger:
        return AppColors.white;
      case AppButtonStyle.secondary:
      case AppButtonStyle.outline:
        return isDark ? AppColors.white : AppColors.n900;
    }
  }
}












