import 'package:flutter/material.dart';
import '../../../../core/models/user_search_result.dart';
import '../../../../core/theme/app_colors.dart';

class UserSearchCard extends StatelessWidget {
  final UserSearchResult user;
  final VoidCallback onFollowTap;
  final VoidCallback onCardTap; // Yeni eklendi

  const UserSearchCard({
    super.key,
    required this.user,
    required this.onFollowTap,
    required this.onCardTap,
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.lightBorder.withOpacity(0.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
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
                    '@${user.userName}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.lightSubtle,
                    ),
                  ),
                ],
              ),
            ),
            _buildFollowButton(),
          ],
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
      color: Colors.transparent,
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
              Icon(icon, color: Colors.white, size: 14),
              const SizedBox(width: 4),
              Text(
                buttonText,
                style: const TextStyle(
                  color: Colors.white,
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
