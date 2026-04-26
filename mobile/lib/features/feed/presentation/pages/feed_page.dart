import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/notes/data/models/note_list_item.dart';
import 'package:mobile/features/notes/data/repositories/note_repository_impl.dart';
import 'package:mobile/features/notes/presentation/pages/note_detail_page.dart';
import 'package:mobile/shared/ui/domain/note/filter_chip_list.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';

final _feedNotesProvider = FutureProvider<List<NoteListItem>>((ref) async {
  final repo = NoteRepositoryImpl();
  return repo.getMyNotes();
});

class FeedPage extends ConsumerStatefulWidget {
  const FeedPage({super.key});

  @override
  ConsumerState<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends ConsumerState<FeedPage> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final notesAsync = ref.watch(_feedNotesProvider);

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        const SliverPageLayout(),

        SliverToBoxAdapter(
          child: FilterChipList(
            filters: const ['Sizin İçin', 'Takip Et', 'Topluluklar', 'Popüler'],
            onSelected: (val) {
              if (val == 'Topluluklar') {
                MainWrapper.globalKey.currentState?.switchToTab(3);
              }
            },
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 16)),

        notesAsync.when(
          loading: () => const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: 60),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
          data: (notes) {
            if (notes.isEmpty) {
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 60),
                  child: Center(
                    child: Text(
                      'Henüz not yok.',
                      style: TextStyle(
                        color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
                      ),
                    ),
                  ),
                ),
              );
            }
            return SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index == notes.length) return const SizedBox(height: 120);
                  final note = notes[index];
                  return _NoteFeedCard(note: note);
                },
                childCount: notes.length + 1,
              ),
            );
          },
        ),
      ],
    );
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
              // Header
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundImage: hasAvatar ? NetworkImage(note.creatorAvatarUrl!) : null,
                    backgroundColor: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.1),
                    child: !hasAvatar
                        ? Icon(Icons.person, size: 18, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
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
                      color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.1),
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
              // Title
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
                    Icon(Icons.folder_outlined, size: 13, color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle),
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
              // Footer
              Row(
                children: [
                  Icon(Icons.favorite_border, size: 16, color: Colors.redAccent.withOpacity(0.7)),
                  const SizedBox(width: 4),
                  Text(
                    '${note.likeCount}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.chat_bubble_outline,
                      size: 16, color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withOpacity(0.7)),
                  const SizedBox(width: 4),
                  Text(
                    '${note.commentCount}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const Spacer(),
                  Icon(Icons.picture_as_pdf_outlined, size: 16,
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
