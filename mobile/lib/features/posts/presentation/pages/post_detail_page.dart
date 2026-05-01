import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/posts/domain/entities/post_entity.dart';
import 'package:mobile/features/posts/presentation/providers/post_provider.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/shared/ui/domain/detail/shared_detail_card.dart';
import 'package:mobile/features/navigation/presentation/pages/main_wrapper.dart';

class PostDetailPage extends ConsumerStatefulWidget {
  final String postId;
  final PostEntity? initialPost;
  final bool isSubPage;

  const PostDetailPage({
    super.key,
    required this.postId,
    this.initialPost,
    this.isSubPage = false,
  });

  @override
  ConsumerState<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends ConsumerState<PostDetailPage> {
  PostEntity? _post;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.initialPost != null) {
      _post = widget.initialPost;
      _isLoading = false;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchPost();
    });
  }

  Future<void> _fetchPost() async {
    try {
      await ref.read(postProvider.notifier).fetchPostById(widget.postId);
      final post = ref.read(postProvider).selectedPost;
      if (mounted) {
        setState(() {
          _post = post;
          _isLoading = false;
          if (post == null) {
            _error = 'Post bulunamadı.';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = 'Bir hata oluştu: $e';
        });
      }
    }
  }

  Future<void> _toggleLike() async {
    if (_post == null) return;
    final success = await ref.read(postProvider.notifier).toggleLike(_post!.id);
    if (success && mounted) {
      // Optimizasyon için yerel state de güncellenebilir veya yeniden fetch edilebilir
      _fetchPost();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        appBar: widget.isSubPage ? null : CustomAppBar(
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: widget.isSubPage
            ? Column(children: [SliverPageLayout.box(context), const Expanded(child: Center(child: CircularProgressIndicator()))])
            : const Center(child: CircularProgressIndicator()),
      );
    }

    if (_post == null) {
      return Scaffold(
        appBar: widget.isSubPage ? null : CustomAppBar(
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.isSubPage) SliverPageLayout.box(context),
              Text(_error ?? 'Post yüklenemedi.'),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _fetchPost, child: const Text('Tekrar Dene')),
            ],
          ),
        ),
      );
    }

    final post = _post!;
    final subtitle = post.communityName != null && post.communityName!.isNotEmpty 
        ? 'Topluluk: ${post.communityName}' 
        : '${post.createdAt.day}/${post.createdAt.month}/${post.createdAt.year}';

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: widget.isSubPage ? null : CustomAppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(
              bottom: widget.isSubPage
                  ? MediaQuery.of(context).padding.bottom + 80
                  : 220,
            ),
            child: Column(
              children: [
                if (widget.isSubPage) SliverPageLayout.box(context),
                SharedDetailCard(
                  title: post.title,
                  description: post.content,
                  creatorName: post.authorName,
                  creatorAvatarUrl: post.authorAvatarUrl,
                  subtitle: subtitle,
                  tagText: 'POST',
                  likeCount: post.likeCount,
                  commentCount: post.commentCount,
                  isLiked: post.isLikedByMe,
                  onLike: _toggleLike,
                  onShare: () {
                    // Implement share
                  },
                  onComment: () {
                    // Scroll to comments
                  },
                  customContent: post.imageUrl != null && post.imageUrl!.isNotEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.network(
                              post.imageUrl!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                          ),
                        )
                      : null,
                ),
                // Yorumlar vs eklenebilir
              ],
            ),
          ),
          if (!widget.isSubPage)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: CustomBottomNavBar(
                currentIndex: 0,
                isHubOpen: false,
                onTap: (index) {
                  if (Navigator.of(context).canPop()) {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  }
                  MainWrapper.globalKey.currentState?.switchToTab(index);
                },
                onAddTap: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  }
                  MainWrapper.globalKey.currentState?.openHub();
                },
              ),
            ),
        ],
      ),
    );
  }
}
