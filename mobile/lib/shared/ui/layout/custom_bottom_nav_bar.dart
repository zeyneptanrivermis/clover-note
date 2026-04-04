import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final bool isHubOpen;
  final Function(int) onTap;
  final VoidCallback onAddTap;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.isHubOpen,
    required this.onTap,
    required this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.lightHeading.withOpacity(0.7)
                  : AppColors.n0.withOpacity(0.7),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: isDark
                    ? AppColors.darkPrimary.withOpacity(0.5)
                    : AppColors.lightPrimary.withOpacity(0.3),
                width: 0.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.n950.withOpacity(0.05),
                  blurRadius: 15,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  context,
                  0,
                  Icons.home_filled,
                  Icons.home_outlined,
                ),
                _buildNavItem(
                  context,
                  1,
                  Icons.search_rounded,
                  Icons.search_outlined,
                ),
                _buildAddButton(isDark),
                _buildNavItem(
                  context,
                  3,
                  Icons.groups_rounded,
                  Icons.groups_outlined,
                ),
                _buildNavItem(
                  context,
                  4,
                  Icons.person_rounded,
                  Icons.person_outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    int index,
    IconData activeIcon,
    IconData inactiveIcon,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isSelected = currentIndex == index;

    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark
                  ? AppColors.darkPrimary.withOpacity(0.15)
                  : AppColors.lightPrimary.withOpacity(0.12))
              : AppColors.transparent,
          shape: BoxShape.circle,
          boxShadow: isSelected ? [
            BoxShadow(
              color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.1),
              blurRadius: 10,
              spreadRadius: 2,
            )
          ] : null,
        ),
        child: Icon(
          isSelected ? activeIcon : inactiveIcon,
          color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildAddButton(bool isDark) {
    return GestureDetector(
      onTap: onAddTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.lightPrimary,
          boxShadow: [
            BoxShadow(
              color: AppColors.lightPrimary.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(
          isHubOpen ? Icons.close : Icons.add,
          color: AppColors.n0,
          size: 20,
        ),
      ),
    );
  }
}











