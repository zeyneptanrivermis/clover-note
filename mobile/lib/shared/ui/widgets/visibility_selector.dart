import 'package:flutter/material.dart';
import 'package:mobile/core/enums/visibility_type.dart';
import 'package:mobile/core/theme/app_colors.dart';

class VisibilitySelector extends StatelessWidget {
  final VisibilityType currentVisibility;
  final Function(VisibilityType) onVisibilityChanged;
  final Color? activeColor;

  const VisibilitySelector({
    super.key,
    required this.currentVisibility,
    required this.onVisibilityChanged,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkSurface : AppColors.white;
    final headingColor = isDark ? AppColors.darkHeading : AppColors.lightHeading;
    final primaryAccent = activeColor ?? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary);

    return Container(
      height: 54,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.darkBorder.withOpacity(0.3) : AppColors.lightBorder.withOpacity(0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.1 : 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOutCubic,
            alignment: _getAlignment(currentVisibility),
            child: FractionallySizedBox(
              widthFactor: 1 / 3,
              child: Container(
                decoration: BoxDecoration(
                  color: primaryAccent,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: primaryAccent.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              _buildOption(context, 'Açık', VisibilityType.public, primaryAccent, headingColor, isDark),
              _buildOption(context, 'Gizli', VisibilityType.private, primaryAccent, headingColor, isDark),
              _buildOption(context, 'Takipçi', VisibilityType.followersOnly, primaryAccent, headingColor, isDark),
            ],
          ),
        ],
      ),
    );
  }

  Alignment _getAlignment(VisibilityType type) {
    switch (type) {
      case VisibilityType.public:
      case VisibilityType.shared: // Added to handle the new shared type
        return Alignment.centerLeft;
      case VisibilityType.private:
        return Alignment.center;
      case VisibilityType.followersOnly:
        return Alignment.centerRight;
    }
  }

  Widget _buildOption(
    BuildContext context,
    String label,
    VisibilityType value,
    Color primaryAccent,
    Color headingColor,
    bool isDark,
  ) {
    final isSelected = currentVisibility == value;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onVisibilityChanged(value),
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              color: isSelected
                  ? (isDark ? AppColors.black : AppColors.white)
                  : headingColor.withOpacity(0.4),
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              fontSize: 13,
            ),
            child: Text(label),
          ),
        ),
      ),
    );
  }
}
