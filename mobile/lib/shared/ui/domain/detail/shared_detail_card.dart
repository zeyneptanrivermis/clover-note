import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class SharedDetailCard extends StatelessWidget {
  final String title;
  final String? description;
  final String? creatorName;
  final String? creatorAvatarUrl;
  final String? subtitle; // e.g., date or repository name
  final String? tagText; // e.g., 'NOT' or 'POST'
  final bool isOwner;
  final int likeCount;
  final int commentCount;
  final int viewCount;
  final bool isLiked;
  final bool isSaved;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;
  final VoidCallback? onSave;
  final VoidCallback? onEdit;
  final VoidCallback? onSetPricing;
  
  // Custom content area (like PDF preview for notes, Image/Poll for posts, Paid lock overlay)
  final Widget? customContent;

  const SharedDetailCard({
    super.key,
    required this.title,
    this.description,
    this.creatorName,
    this.creatorAvatarUrl,
    this.subtitle,
    this.tagText,
    this.isOwner = false,
    this.likeCount = 0,
    this.commentCount = 0,
    this.viewCount = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.onLike,
    this.onComment,
    this.onShare,
    this.onSave,
    this.onEdit,
    this.onSetPricing,
    this.customContent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hasAvatar = creatorAvatarUrl != null && creatorAvatarUrl!.isNotEmpty;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(isDark ? 0.3 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: isDark ? AppColors.darkBorder.withOpacity(0.5) : AppColors.lightBorder.withOpacity(0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author Info Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: hasAvatar ? NetworkImage(creatorAvatarUrl!) : null,
                  backgroundColor: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.1),
                  child: !hasAvatar
                      ? Icon(Icons.person, size: 20, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        creatorName ?? '',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                          ),
                        ),
                    ],
                  ),
                ),
                if (isOwner) ...[
                  if (onEdit != null)
                    IconButton(
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(4),
                      icon: Icon(Icons.edit_note_rounded,
                          size: 18,
                          color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary),
                      onPressed: onEdit,
                    ),
                  const SizedBox(width: 4),
                  if (onSetPricing != null)
                    IconButton(
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(4),
                      icon: const Icon(Icons.sell_rounded,
                          size: 16,
                          color: AppColors.warningPrimary),
                      onPressed: onSetPricing,
                    ),
                  const SizedBox(width: 8),
                ],
                if (tagText != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      tagText!,
                      style: TextStyle(
                        color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Title and Description
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.white : AppColors.lightHeading,
                        ),
                      ),
                    ),
                  ],
                ),
                if (description != null && description!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    description!,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: isDark ? AppColors.white.withOpacity(0.9) : AppColors.lightHeading.withOpacity(0.8),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
              ],
            ),
          ),

          if (customContent != null) customContent!,

          // Actions Footer
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onLike,
                  child: Row(
                    children: [
                      Icon(
                        isLiked ? Icons.favorite : Icons.favorite_border,
                        color: Colors.redAccent.withOpacity(isLiked ? 1.0 : 0.8),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text('$likeCount', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                GestureDetector(
                  onTap: onComment,
                  child: Row(
                    children: [
                      Icon(Icons.chat_bubble_outline_rounded, color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.8), size: 20),
                      const SizedBox(width: 8),
                      Text('$commentCount', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
                    ],
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.visibility_outlined,
                  size: 16,
                  color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                ),
                const SizedBox(width: 4),
                Text(
                  '$viewCount',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                  ),
                ),
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: onShare,
                  child: Icon(Icons.share_outlined, color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle, size: 22),
                ),
                if (onSave != null) ...[
                  const SizedBox(width: 20),
                  GestureDetector(
                    onTap: onSave,
                    child: Icon(
                      isSaved ? Icons.bookmark_rounded : Icons.bookmark_outline,
                      color: isSaved
                          ? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                          : (isDark ? AppColors.darkSubtle : AppColors.lightSubtle),
                      size: 22,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
