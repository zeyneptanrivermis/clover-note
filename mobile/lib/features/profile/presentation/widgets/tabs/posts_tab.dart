import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/posts/domain/entities/post_entity.dart';
import 'package:mobile/features/posts/domain/models/create_post_request.dart';
import 'package:mobile/features/posts/presentation/providers/post_provider.dart';
import 'package:mobile/features/navigation/presentation/pages/main_wrapper.dart';
import 'package:mobile/features/posts/presentation/pages/post_detail_page.dart';

class PostsTab extends ConsumerStatefulWidget {
  final bool isDark;
  final String userId;

  const PostsTab({super.key, required this.isDark, required this.userId});

  @override
  ConsumerState<PostsTab> createState() => _PostsTabState();
}

class _PostsTabState extends ConsumerState<PostsTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  List<PostEntity> _posts = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() { _isLoading = true; _error = null; });
    try {
      final useCase = ref.read(getUserPostsUseCaseProvider);
      final result = await useCase(GetPagedPostsParams(id: widget.userId));
      result.fold(
        (f) {
          if (mounted) setState(() { _error = 'Postlar yüklenemedi.'; _isLoading = false; });
        },
        (posts) {
          if (mounted) setState(() { _posts = posts; _isLoading = false; });
        },
      );
    } catch (e) {
      if (mounted) setState(() { _error = 'Postlar yüklenemedi.'; _isLoading = false; });
    }
  }

  String _timeAgo(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays >= 30) return DateFormat('d MMM yyyy', 'tr_TR').format(dt);
    if (diff.inDays > 0) return '${diff.inDays}g önce';
    if (diff.inHours > 0) return '${diff.inHours}sa önce';
    if (diff.inMinutes > 0) return '${diff.inMinutes}dk önce';
    return 'Az önce';
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = widget.isDark;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.brandPrimary));
    }

    if (_error != null) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.error_outline, size: 48, color: AppColors.lightSubtle),
          const SizedBox(height: 12),
          Text(_error!, style: const TextStyle(color: AppColors.lightSubtle)),
          const SizedBox(height: 16),
          TextButton(onPressed: _load, child: const Text('Tekrar Dene')),
        ]),
      );
    }

    if (_posts.isEmpty) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(
            Icons.article_outlined,
            size: 64,
            color: isDark
                ? AppColors.white.withOpacity(0.2)
                : AppColors.lightSubtle.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Henüz post yok.',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.white.withOpacity(0.4)
                  : AppColors.lightSubtle,
            ),
          ),
        ]),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      color: AppColors.brandPrimary,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        physics: const BouncingScrollPhysics(),
        itemCount: _posts.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) => _ProfilePostCard(
          post: _posts[i],
          isDark: isDark,
          timeAgo: _timeAgo(_posts[i].createdAt),
        ),
      ),
    );
  }
}

class _ProfilePostCard extends StatelessWidget {
  final PostEntity post;
  final bool isDark;
  final String timeAgo;

  const _ProfilePostCard({
    required this.post,
    required this.isDark,
    required this.timeAgo,
  });

  bool get _isPoll => post.poll != null;

  @override
  Widget build(BuildContext context) {
    final headingColor = isDark ? AppColors.darkHeading : AppColors.lightHeading;
    final bodyColor = isDark ? AppColors.darkBody : AppColors.lightBody;
    final subtleColor = isDark ? AppColors.n500 : AppColors.lightSubtle;

    return GestureDetector(
      onTap: () {
        MainWrapper.globalKey.currentState?.pushPage(
          PostDetailPage(postId: post.id, initialPost: post, isSubPage: true),
          title: post.title,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? AppColors.white.withOpacity(0.06)
                : AppColors.lightSurface,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _TypeBadge(isPoll: _isPoll),
                const SizedBox(width: 8),
                if (post.communityName != null)
                  Expanded(
                    child: Text(
                      post.communityName!,
                      style: TextStyle(fontSize: 12, color: subtleColor),
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                else
                  const Spacer(),
                Text(
                  timeAgo,
                  style: TextStyle(fontSize: 11, color: subtleColor),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              post.title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: headingColor,
                letterSpacing: -0.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (!_isPoll &&
                post.content != null &&
                post.content!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                post.content!,
                style: TextStyle(fontSize: 14, color: bodyColor, height: 1.4),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (_isPoll) ...[
              const SizedBox(height: 12),
              _PollPreview(poll: post.poll!, isDark: isDark),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.favorite_border_rounded,
                    size: 16, color: subtleColor),
                const SizedBox(width: 4),
                Text('${post.likeCount}',
                    style: TextStyle(fontSize: 13, color: subtleColor)),
                const SizedBox(width: 16),
                Icon(Icons.chat_bubble_outline_rounded,
                    size: 16, color: subtleColor),
                const SizedBox(width: 4),
                Text('${post.commentCount}',
                    style: TextStyle(fontSize: 13, color: subtleColor)),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  final bool isPoll;
  const _TypeBadge({required this.isPoll});

  @override
  Widget build(BuildContext context) {
    final color = isPoll ? Colors.purple : AppColors.brandPrimary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isPoll ? 'ANKET' : 'POST',
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _PollPreview extends StatelessWidget {
  final PollEntity poll;
  final bool isDark;

  const _PollPreview({required this.poll, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final options = poll.options.take(3).toList();
    final subtleColor = isDark ? AppColors.n500 : AppColors.lightSubtle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...options.map((opt) {
          final isVoted = poll.myVotedOptionIds.contains(opt.id);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        opt.optionText,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isVoted ? FontWeight.w700 : FontWeight.w500,
                          color: isDark ? AppColors.n200 : AppColors.lightBody,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '%${opt.percentage.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: opt.percentage / 100,
                    backgroundColor:
                        isDark ? AppColors.n800 : AppColors.n100,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isVoted
                          ? AppColors.brandPrimary
                          : AppColors.brandPrimary.withOpacity(0.4),
                    ),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          );
        }),
        if (poll.options.length > 3)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              '+${poll.options.length - 3} seçenek daha',
              style: TextStyle(fontSize: 12, color: subtleColor),
            ),
          ),
        Text(
          '${poll.totalVotes} oy • ${poll.isExpired ? "Kapandı" : "Devam ediyor"}',
          style: TextStyle(fontSize: 12, color: subtleColor),
        ),
      ],
    );
  }
}
