import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/posts/presentation/providers/post_provider.dart';
import 'package:mobile/features/posts/domain/entities/post_entity.dart';
import 'package:mobile/features/posts/presentation/pages/post_detail_page.dart';
import 'package:mobile/features/posts/presentation/widgets/post_card.dart';
import 'package:mobile/features/navigation/presentation/pages/main_wrapper.dart';

class HubFeedTab extends ConsumerWidget {
  final bool isDark;
  final String communityId;
  const HubFeedTab({super.key, required this.isDark, required this.communityId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(communityPostsFamilyProvider(communityId));
    final theme = Theme.of(context);

    return postsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.brandPrimary),
      ),
      error: (e, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: AppColors.grey500),
            const SizedBox(height: 12),
            Text(
              'Postlar yüklenemedi.',
              style: TextStyle(color: AppColors.grey500),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => ref.invalidate(communityPostsFamilyProvider(communityId)),
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
      data: (posts) {
        if (posts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.dynamic_feed_outlined, size: 64, color: AppColors.grey500),
                const SizedBox(height: 16),
                Text(
                  'Henüz paylaşım yapılmamış.',
                  style: TextStyle(color: AppColors.grey500),
                ),
              ],
            ),
          );
        }

        final pinnedPosts = posts.where((p) => p.isPinned).toList();
        final regularPosts = posts.where((p) => !p.isPinned).toList();

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(communityPostsFamilyProvider(communityId)),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            children: [
              if (pinnedPosts.isNotEmpty) ...[
                _buildPinnedPost(context, theme, pinnedPosts.first),
                const SizedBox(height: 16),
              ],
              ...regularPosts.map((post) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: PostCard(post: post, isDark: isDark),
                  )),
              const SizedBox(height: 100),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPinnedPost(BuildContext context, ThemeData theme, PostEntity post) {
    return GestureDetector(
      onTap: () => MainWrapper.globalKey.currentState?.pushPage(
        PostDetailPage(postId: post.id, initialPost: post, isSubPage: true),
        title: post.title,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.lightPrimary.withOpacity(0.1)
              : const Color(0xFFF1F5FF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? AppColors.lightPrimary.withOpacity(0.3)
                : const Color(0xFFDCE4FF),
          ),
        ),
        child: Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.lightPrimary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.campaign, color: AppColors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'SABİTLENMİŞ',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.lightPrimary,
                              letterSpacing: 0.5,
                            ),
                          ),
                          Text(
                            _timeAgo(post.createdAt),
                            style: TextStyle(
                              fontSize: 10,
                              color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        post.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.white : AppColors.lightHeading,
                        ),
                      ),
                      if (post.content != null && post.content!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          post.content!,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? AppColors.darkBody : AppColors.lightBody,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              right: -10,
              bottom: -10,
              child: Opacity(
                opacity: 0.1,
                child: Icon(
                  Icons.push_pin,
                  size: 60,
                  color: isDark ? AppColors.white : AppColors.lightPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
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
