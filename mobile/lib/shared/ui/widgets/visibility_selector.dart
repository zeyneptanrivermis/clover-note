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

    return Column(
      children: [
        _buildCard(
          context: context,
          label: 'Halka Açık',
          subtitle: 'Herkes tarafından bulunabilir ve görüntülenebilir',
          value: VisibilityType.public,
          icon: Icons.public_rounded,
          primaryAccent: primaryAccent,
          headingColor: headingColor,
          isDark: isDark,
          cardColor: cardColor,
        ),
        const SizedBox(height: 12),
        _buildCard(
          context: context,
          label: 'Özel',
          subtitle: 'Sadece davet edilenler veya onaylananlar görebilir',
          value: VisibilityType.private,
          icon: Icons.lock_rounded,
          primaryAccent: primaryAccent,
          headingColor: headingColor,
          isDark: isDark,
          cardColor: cardColor,
        ),
        const SizedBox(height: 12),
        _buildCard(
          context: context,
          label: 'Sadece Takipçiler',
          subtitle: 'Sadece sizi takip eden kullanıcılar erişebilir',
          value: VisibilityType.followersOnly,
          icon: Icons.people_alt_rounded,
          primaryAccent: primaryAccent,
          headingColor: headingColor,
          isDark: isDark,
          cardColor: cardColor,
        ),
      ],
    );
  }

  Widget _buildCard({
    required BuildContext context,
    required String label,
    required String subtitle,
    required VisibilityType value,
    required IconData icon,
    required Color primaryAccent,
    required Color headingColor,
    required bool isDark,
    required Color cardColor,
  }) {
    final isSelected = currentVisibility == value;
    final borderColor = isSelected ? primaryAccent : (isDark ? AppColors.darkBorder.withOpacity(0.3) : AppColors.lightBorder.withOpacity(0.5));

    return InkWell(
      onTap: () => onVisibilityChanged(value),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? primaryAccent.withOpacity(isDark ? 0.15 : 0.08) : cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: primaryAccent.withOpacity(0.2),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            if (!isSelected)
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.1 : 0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected ? primaryAccent : (isDark ? AppColors.n800 : AppColors.n100),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : (isDark ? AppColors.n400 : AppColors.n600),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: headingColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: (isDark ? AppColors.darkSubtle : AppColors.lightBody).withOpacity(0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppColors.successPrimary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 14,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
