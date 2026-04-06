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
    return InkWell(
      onTap: onCardTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.lightBorder.withOpacity(0.5)),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundImage: user.avatarUrl != null ? NetworkImage(user.avatarUrl!) : null,
              backgroundColor: AppColors.lightPrimary.withOpacity(0.1),
              child: user.avatarUrl == null
                  ? const Icon(Icons.person, color: AppColors.lightPrimary)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.fullName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.lightHeading,
                    ),
                  ),
                  Text(
                    user.userName.isNotEmpty ? '@${user.userName}' : '@kullanici',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.lightSubtle,
                    ),
                  ),
                ],
              ),
            ),
            if (onRemoveTap != null) _buildRemoveButton(),
            if (onRemoveTap != null) const SizedBox(width: 8),
            _buildFollowButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildRemoveButton() {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onRemoveTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.red.withOpacity(0.3)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.person_remove, color: Colors.red, size: 14),
              SizedBox(width: 4),
              Text(
                'Çıkar',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFollowButton() {
    Color buttonColor;
    String buttonText;
    IconData icon;

    switch (user.followStatus) {
      case FollowStatus.following:
        buttonColor = Colors.green;
        buttonText = 'Takibi Bırak';
        icon = Icons.check;
        break;
      case FollowStatus.pending:
        buttonColor = Colors.orange;
        buttonText = 'Beklemede';
        icon = Icons.access_time;
        break;
      case FollowStatus.none:
      default:
        buttonColor = AppColors.lightPrimary;
        buttonText = 'Takip Et';
        icon = Icons.person_add;
        break;
    }

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: () {
          print('--- Takip Butonuna Basıldı: ${user.userName} ---');
          onFollowTap();
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: buttonColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: AppColors.white, size: 14),
              const SizedBox(width: 4),
              Text(
                buttonText,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}









