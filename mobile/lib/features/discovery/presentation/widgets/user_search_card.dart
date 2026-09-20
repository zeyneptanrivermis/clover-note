import 'package:flutter/material.dart';
import '../../../../core/models/user_search_result.dart';
import 'package:mobile/core/theme/app_colors.dart';

class UserSearchCard extends StatelessWidget {
  final UserSearchResult user;
  final VoidCallback onFollowTap;
  final VoidCallback onCardTap;
  final VoidCallback? onRemoveTap; // Takipçi çıkarma için eklendi

  const UserSearchCard({
    super.key,
    required this.user,
    required this.onFollowTap,
    required this.onCardTap,
    this.onRemoveTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onCardTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark 
              ? AppColors.darkPrimary.withOpacity(0.1)
              : AppColors.lightBorder.withOpacity(0.3),
            width: 0.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(isDark ? 0.15 : 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Avatar
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.lightPrimary.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: CircleAvatar(
                  radius: 28,
                  backgroundImage: user.avatarUrl != null 
                    ? NetworkImage(user.avatarUrl!)
                    : null,
                  backgroundColor: AppColors.lightPrimary.withOpacity(0.1),
                  child: user.avatarUrl == null
                    ? Icon(
                        Icons.person_rounded,
                        color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                        size: 28,
                      )
                    : null,
                ),
              ),
              const SizedBox(width: 16),

              // User Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      user.userName.isNotEmpty ? user.userName : user.fullName,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: isDark ? AppColors.n0 : AppColors.lightHeading,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      user.fullName.isNotEmpty ? user.fullName : (user.userName.isNotEmpty ? '@${user.userName}' : ''),
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark 
                          ? AppColors.white.withOpacity(0.55)
                          : AppColors.lightSubtle,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Buttons
              if (onRemoveTap != null) _buildRemoveButton(isDark),
              if (onRemoveTap != null) const SizedBox(width: 8),
              _buildFollowButton(isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRemoveButton(bool isDark) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onRemoveTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF262626) : const Color(0xFFEFEFEF),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark ? Colors.white.withOpacity(0.12) : Colors.black.withOpacity(0.08),
              width: 0.8,
            ),
          ),
          child: Text(
            'Kaldır',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.white : AppColors.lightHeading,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFollowButton(bool isDark) {
    Color buttonColor;
    Color buttonTextColor;
    String label;
    Border? border;

    switch (user.followStatus) {
      case FollowStatus.following:
        buttonColor = isDark ? const Color(0xFF262626) : const Color(0xFFEFEFEF);
        buttonTextColor = isDark ? AppColors.white : AppColors.lightHeading;
        label = 'Takip Ediliyor';
        border = Border.all(
          color: isDark ? Colors.white.withOpacity(0.12) : Colors.black.withOpacity(0.08),
          width: 0.8,
        );
        break;
      case FollowStatus.pending:
        buttonColor = isDark ? const Color(0xFF262626) : const Color(0xFFEFEFEF);
        buttonTextColor = isDark ? const Color(0xFFE0A050) : const Color(0xFFD97706);
        label = 'İstek Atıldı';
        border = Border.all(
          color: isDark ? Colors.white.withOpacity(0.12) : Colors.black.withOpacity(0.08),
          width: 0.8,
        );
        break;
      case FollowStatus.none:
      default:
        buttonColor = AppColors.lightPrimary;
        buttonTextColor = AppColors.white;
        label = 'Takip Et';
        border = null;
        break;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onFollowTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: buttonColor,
            borderRadius: BorderRadius.circular(8),
            border: border,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: buttonTextColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}









