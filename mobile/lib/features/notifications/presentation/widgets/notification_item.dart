import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

enum NotificationType { interaction, system, invite }

class NotificationItem extends StatelessWidget {
  final NotificationType type;
  final String avatarUrl;
  final String title;
  final String subtitle;
  final String timeAgo;
  final bool isUnread;
  final VoidCallback? onTap;
  final Widget? trailingAction; // For "Accept/Decline" buttons etc.

  const NotificationItem({
    super.key,
    required this.type,
    required this.avatarUrl,
    required this.title,
    required this.subtitle,
    required this.timeAgo,
    this.isUnread = false,
    this.onTap,
    this.trailingAction,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgDarkSecondary,
          borderRadius: BorderRadius.circular(16),
          border: isUnread 
              ? Border.all(color: AppColors.primaryBlue.withOpacity(0.5)) 
              : Border.all(color: Colors.transparent),
          boxShadow: [
            if (isUnread)
              BoxShadow(
                color: AppColors.primaryBlue.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar
                _buildAvatar(),
                const SizedBox(width: 12),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            timeAgo,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.4,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (isUnread) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryBlue,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Yeni Etkileşim', 
                              style: TextStyle(color: AppColors.primaryBlue, fontSize: 11, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (trailingAction != null) ...[
              const SizedBox(height: 16),
              trailingAction!,
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    IconData? icon;
    Color color = AppColors.primaryBlue;

    if (type == NotificationType.system) {
      icon = Icons.auto_awesome; 
      color = AppColors.primaryBlue;
    } else if (type == NotificationType.invite) {
      icon = Icons.person_add;
    }

    if (avatarUrl.startsWith('http')) {
      return Stack(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundImage: NetworkImage(avatarUrl),
          ),
          if (type == NotificationType.interaction)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: AppColors.bgDarkSecondary,
                  shape: BoxShape.circle,
                ),
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: const BoxDecoration(
                    color: AppColors.statusError,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.favorite, size: 8, color: Colors.white),
                ),
              ),
            ),
        ],
      );
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
