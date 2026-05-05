import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/posts/domain/entities/post_entity.dart';
import 'package:mobile/features/posts/presentation/pages/post_detail_page.dart';

class PostCard extends StatelessWidget {
  final PostEntity post;
  final bool isDark;

  const PostCard({
    super.key,
    required this.post,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PostDetailPage(postId: post.id, initialPost: post)),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(isDark ? 0.2 : 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundImage: (post.authorAvatarUrl?.isNotEmpty ?? false)
                      ? NetworkImage(post.authorAvatarUrl!)
                      : null,
                  child: (post.authorAvatarUrl?.isEmpty ?? true)
                      ? const Icon(Icons.person, size: 18)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorName ?? post.authorUsername ?? 'Kullanıcı',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.white : AppColors.lightHeading,
                        ),
                      ),
                      Text(
                        _timeAgo(post.createdAt),
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                        ),
                      ),
                    ],
                  ),
                ),
                if (post.communityName != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.brandPrimary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      post.communityName!,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.brandPrimary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              post.title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.white : AppColors.lightHeading,
              ),
            ),
            if (post.content != null && post.content!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                post.content!,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? AppColors.darkBody : AppColors.lightBody,
                  height: 1.5,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (post.imageUrl != null && post.imageUrl!.isNotEmpty) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  post.imageUrl!,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ],
            if (post.poll != null) ...[
              const SizedBox(height: 12),
              _buildPollPreview(theme, post.poll!),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                _buildActionIcon(
                  post.isLikedByMe ? Icons.favorite : Icons.favorite_border,
                  '${post.likeCount}',
                  post.isLikedByMe ? Colors.redAccent : null,
                ),
                const SizedBox(width: 16),
                _buildActionIcon(Icons.chat_bubble_outline_rounded, '${post.commentCount}'),
                const Spacer(),
                Icon(
                  Icons.visibility_outlined,
                  size: 16,
                  color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                ),
                const SizedBox(width: 4),
                Text(
                  '${post.viewCount}',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPollPreview(ThemeData theme, PollEntity poll) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.brandPrimary.withOpacity(isDark ? 0.1 : 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.brandPrimary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.poll_outlined, size: 16, color: AppColors.brandPrimary),
              const SizedBox(width: 6),
              const Text(
                'ANKET',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: AppColors.brandPrimary,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              Text(
                '${poll.totalVotes} oy',
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            poll.question,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.white : AppColors.lightHeading,
            ),
          ),
          const SizedBox(height: 6),
          ...poll.options.take(2).map((opt) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.brandPrimary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        opt.optionText,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.darkBody : AppColors.lightBody,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '%${opt.percentage.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.brandPrimary,
                      ),
                    ),
                  ],
                ),
              )),
          if (poll.options.length > 2)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '+${poll.options.length - 2} seçenek daha',
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActionIcon(IconData icon, String label, [Color? color]) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: color ?? (isDark ? AppColors.darkSubtle : AppColors.lightSubtle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
          ),
        ),
      ],
    );
  }

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return '${diff.inMinutes}dk önce';
    if (diff.inHours < 24) return '${diff.inHours}sa önce';
    if (diff.inDays < 30) return '${diff.inDays}g önce';
    if (diff.inDays < 365) return '${(diff.inDays / 30).floor()}ay önce';
    return '${(diff.inDays / 365).floor()}y önce';
  }
}
