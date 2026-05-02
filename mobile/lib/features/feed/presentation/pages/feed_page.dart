import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/feed/presentation/providers/feed_provider.dart';
import 'package:mobile/features/notes/data/models/note_list_item.dart';
import 'package:mobile/features/notes/presentation/pages/note_detail_page.dart';
import 'package:mobile/features/posts/domain/entities/post_entity.dart';
import 'package:mobile/features/posts/presentation/widgets/post_card.dart';
import 'package:mobile/shared/ui/domain/note/filter_chip_list.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';

class FeedPage extends ConsumerStatefulWidget {
  const FeedPage({super.key});

  @override
  ConsumerState<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends ConsumerState<FeedPage> {
  final _scrollController = ScrollController();

  static const _filters = ['Sizin İçin', 'Takip Ettiklerim', 'Topluluklar', 'Popüler'];
  static const _feedTypes = {
    'Sizin İçin': FeedType.forYou,
    'Takip Ettiklerim': FeedType.following,
    'Topluluklar': FeedType.community,
    'Popüler': FeedType.trending,
  };

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      ref.read(feedProvider.notifier).loadMore();
    }
  }

  void _onFilterSelected(String val) {
    final type = _feedTypes[val];
    if (type != null) {
      ref.read(feedProvider.notifier).loadFeed(type);
    }
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(feedProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final currentFilter = _feedTypes.entries
        .firstWhere((e) => e.value == feed.type, orElse: () => _feedTypes.entries.first)
        .key;

    return RefreshIndicator(
      onRefresh: () => ref.read(feedProvider.notifier).refresh(),
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          const SliverPageLayout(),

          SliverToBoxAdapter(
            child: FilterChipList(
              filters: _filters,
              icons: const [
                Icons.auto_awesome_rounded,
                Icons.person_add_outlined,
                Icons.groups_outlined,
                Icons.local_fire_department_rounded,
              ],
              initialValue: currentFilter,
              onSelected: _onFilterSelected,
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          if (feed.isLoading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 60),
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          else if (feed.error != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Center(
                  child: Text(
                    feed.error!,
                    style: TextStyle(
                      color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                    ),
                  ),
                ),
              ),
            )
          else if (feed.items.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Center(
                  child: Text(
                    _emptyMessage(feed.type),
                    style: TextStyle(
                      color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                    ),
                  ),
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index == feed.items.length) {
                    return feed.isLoadingMore
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : const SizedBox(height: 120);
                  }
                  
                  final item = feed.items[index];
                  if (item is NoteListItem) {
                    return _NoteFeedCard(note: item);
                  } else if (item is PostEntity) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: PostCard(post: item, isDark: isDark),
                    );
                  }
                  return const SizedBox.shrink();
                },
                childCount: feed.items.length + 1,
              ),
            ),
        ],
      ),
    );
  }

  String _emptyMessage(FeedType type) {
    switch (type) {
      case FeedType.following:
        return 'Takip ettiğin kullanıcıların paylaşımı yok.';
      case FeedType.trending:
        return 'Şu an popüler içerik bulunmuyor.';
      case FeedType.community:
        return 'Katıldığın topluluklarda henüz içerik yok.';
      case FeedType.forYou:
        return 'Henüz öneri yok.';
    }
  }
}

class _NoteFeedCard extends StatelessWidget {
  final NoteListItem note;

  const _NoteFeedCard({required this.note});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final timeAgo = _formatTimeAgo(note.createdAt);
    final hasAvatar = note.creatorAvatarUrl != null && note.creatorAvatarUrl!.isNotEmpty;

    return GestureDetector(
      onTap: () => MainWrapper.globalKey.currentState?.pushPage(
        NoteDetailPage(noteItem: note, title: note.title, isSubPage: true),
        title: note.title,
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20, left: 16, right: 16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark ? AppColors.darkBorder.withOpacity(0.5) : AppColors.lightBorder,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(isDark ? 0.3 : 0.05),
              blurRadius: 10,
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
                  CircleAvatar(
                    radius: 18,
                    backgroundImage: hasAvatar ? NetworkImage(note.creatorAvatarUrl!) : null,
                    backgroundColor:
                        (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.1),
                    child: !hasAvatar
                        ? Icon(Icons.person,
                            size: 18,
                            color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          note.creatorName ?? 'Bilinmeyen',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                          ),
                        ),
                        Text(
                          timeAgo,
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'NOT',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                note.title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                ),
              ),
              if (note.description != null && note.description!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  note.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                    height: 1.5,
                  ),
                ),
              ],
              if (note.repositoryName != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.folder_outlined,
                        size: 13,
                        color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle),
                    const SizedBox(width: 4),
                    Text(
                      note.repositoryName!,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.favorite_border, size: 16, color: Colors.redAccent.withOpacity(0.7)),
                  const SizedBox(width: 4),
                  Text('${note.likeCount}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(width: 16),
                  Icon(Icons.chat_bubble_outline,
                      size: 16,
                      color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                          .withOpacity(0.7)),
                  const SizedBox(width: 4),
                  Text('${note.commentCount}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const Spacer(),
                  Icon(Icons.picture_as_pdf_outlined,
                      size: 16,
                      color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle),
                  const SizedBox(width: 4),
                  Text(
                    'PDF',
                    style: TextStyle(
                        fontSize: 11,
                        color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTimeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return '${diff.inMinutes} dk önce';
    if (diff.inHours < 24) return '${diff.inHours} sa önce';
    if (diff.inDays < 7) return '${diff.inDays} gün önce';
    return '${date.day}/${date.month}/${date.year}';
  }
}
