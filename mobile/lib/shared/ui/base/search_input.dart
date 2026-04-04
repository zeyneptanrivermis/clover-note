import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class SearchInput extends StatelessWidget {
  final String hintText;
  final TextEditingController? controller;
  final Function(String)? onChanged;
  final VoidCallback? onFilterTap;

  const SearchInput({
    super.key,
    this.hintText = 'Ders notlarÄ±, kurslar ara...',
    this.controller,
    this.onChanged,
    this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: isDark 
                ? AppColors.darkSurface.withOpacity(0.8) 
                : AppColors.n0.withOpacity(0.9),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.n950.withOpacity(isDark ? 0.2 : 0.03),
                  blurRadius: 15,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: isDark 
                  ? AppColors.darkBorder.withOpacity(0.5) 
                  : AppColors.lightBorder.withOpacity(0.5),
                width: 1,
              ),
            ),
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              cursorColor: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
              textAlignVertical: TextAlignVertical.center,
              style: TextStyle(
                color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(
                  color: isDark 
                    ? AppColors.darkSubtle.withOpacity(0.6) 
                    : AppColors.lightSubtle.withOpacity(0.6),
                  fontSize: 15,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                  size: 22,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Material(
          color: AppColors.transparent,
          child: InkWell(
            onTap: onFilterTap,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: isDark 
                  ? AppColors.darkSurface.withOpacity(0.8) 
                  : AppColors.n0.withOpacity(0.9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark 
                    ? AppColors.darkBorder.withOpacity(0.5) 
                    : AppColors.lightBorder.withOpacity(0.5),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.n950.withOpacity(isDark ? 0.2 : 0.03),
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.tune_rounded,
                color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                size: 22,
              ),
            ),
          ),
        ),
      ],
    );
  }
}











