import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

enum NotificationType { interaction, system, invite, academic, social }

class NotificationItem extends StatelessWidget {
  final NotificationType type;
  final String avatarUrl;
  final String title;
  final String subtitle;
  final String timeAgo;
  final bool isUnread;
  final VoidCallback? onTap;
  final Widget? trailingAction;
  final String? category; // e.g., "Social", "Academic"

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
    this.category,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.bgSecondary(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderPrimary(context)),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            if (isUnread)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 4,
                child: Container(color: AppColors.brandPrimary),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildAvatar(context),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontSize: 15,
                                  color: AppColors.textPrimary(context),
                                  fontFamily: 'Lexend',
                                ),
                                children: _buildTitleSpans(),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                if (category != null) ...[
                                  Container(
                                    width: 4,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: AppColors.borderPrimary(context),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '$category • ',
                                    style: TextStyle(
                                      color: AppColors.textTertiary(context),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                                Text(
                                  timeAgo,
                                  style: TextStyle(
                                    color: AppColors.textTertiary(context),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (type == NotificationType.interaction &&
                          trailingAction == null)
                        _buildThumbnailPlaceholder(context),
                      if (type == NotificationType.system &&
                          trailingAction == null)
                        Icon(
                          Icons.chevron_right,
                          color: AppColors.borderPrimary(context),
                          size: 20,
                        ),
                    ],
                  ),
                  if (trailingAction != null) ...[
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.only(left: 64),
                      child: trailingAction!,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<InlineSpan> _buildTitleSpans() {
    if (title.contains(':')) {
      final parts = title.split(':');
      return [
        TextSpan(text: '${parts[0]}: '),
        TextSpan(
          text: parts[1],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.brandPrimary,
          ),
        ),
      ];
    }

    final words = title.split(' ');
    return words.map((word) {
      final isBold =
          word == 'Alex' ||
          word == 'Sarah' ||
          word == 'CS101' ||
          word == 'Community' ||
          word == 'Contributor';
      return TextSpan(
        text: '$word ',
        style: TextStyle(
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
        ),
      );
    }).toList();
  }

  Widget _buildAvatar(BuildContext context) {
    if (type == NotificationType.academic) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFFFEDD5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.schedule, color: Color(0xFFEA580C)),
          ),
          Positioned(
            top: -4,
            right: -4,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.bgSecondary(context), width: 2),
              ),
            ),
          ),
        ],
      );
    }

    if (type == NotificationType.system) {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.brandPrimary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.groups, color: AppColors.brandPrimary),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            image: DecorationImage(
              image: NetworkImage(avatarUrl),
              fit: BoxFit.cover,
            ),
            border: Border.all(color: AppColors.borderPrimary(context)),
          ),
        ),
        if (type == NotificationType.interaction ||
            type == NotificationType.social)
          Positioned(
            bottom: -4,
            right: -4,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.bgSecondary(context),
                shape: BoxShape.circle,
                boxShadow: const [BoxShadow(color: AppColors.black12, blurRadius: 4)],
              ),
              child: const Icon(Icons.favorite, size: 12, color: Colors.pink),
            ),
          ),
      ],
    );
  }

  Widget _buildThumbnailPlaceholder(BuildContext context) {
    return Container(
      width: 40,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.bgTertiary(context),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderPrimary(context)),
      ),
      padding: const EdgeInsets.all(4),
      child: Column(
        children: [
          Container(
            height: 4,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.borderPrimary(context),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 4,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.borderPrimary(context),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 4,
            width: 24,
            decoration: BoxDecoration(
              color: AppColors.borderPrimary(context),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
