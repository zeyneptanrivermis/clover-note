import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../../../features/notes/presentation/pages/note_detail_page.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';
import '../../../../features/notes/presentation/providers/bookmark_provider.dart';
import '../../../../features/notes/presentation/providers/collection_provider.dart';
import '../../../../features/notes/presentation/widgets/save_note_sheet.dart';

class DiscoveryNoteCard extends ConsumerWidget {
  final String title;
  final String author;
  final String rating;
  final String reviews;
  final String viewCount;
  final String tag; // TYPED, HANDWRITTEN
  final Color? color;
  final String noteId;

  const DiscoveryNoteCard({
    super.key,
    required this.title,
    required this.author,
    required this.rating,
    required this.reviews,
    required this.viewCount,
    required this.tag,
    this.color,
    required this.noteId,
  });

  void _showCollectionSelector(BuildContext context, WidgetRef ref, String noteId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SaveNoteSheet(
        noteId: noteId,
        noteTitle: title,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBookmarked = ref.watch(bookmarkProvider.select((s) => s.bookmarkStatus[noteId] ?? false));
    return GestureDetector(
      onTap: () {
        MainWrapper.globalKey.currentState?.pushPage(
          NoteDetailPage(noteId: noteId, title: title, isSubPage: true),
          title: title,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.darkPrimary,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.lightBorder.withOpacity(0.5)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Image / Color
            Expanded(
              child: Container(
                color:
                    color ??
                    AppColors.lightPrimary.withOpacity(
                      0.2,
                    ), // Fallback or image
                padding: const EdgeInsets.all(10),
                child: Stack(
                  children: [
                    // Tag
                    Positioned(
                      top: 0,
                      left: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.n950.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          tag.toUpperCase(),
                          style: TextStyle(
                            color: AppColors.n0,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    // Bookmark
                    Positioned(
                      top: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () {
                          _showCollectionSelector(context, ref, noteId);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: isBookmarked 
                                ? AppColors.lightPrimary.withOpacity(0.9)
                                : AppColors.n0.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_outline,
                            size: 14,
                            color: AppColors.n0,
                          ),
                        ),
                      ),
                    ),
                    // Mockup Content Line
                    Center(
                      child: Icon(
                        Icons.edit_document,
                        size: 40,
                        color: AppColors.n0.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Info Body
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.lightHeading,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        size: 12,
                        color: AppColors.warningPrimary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$rating ($reviews)',
                        style: const TextStyle(
                          color: AppColors.lightBody,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.visibility_rounded,
                        size: 12,
                        color: AppColors.lightBody.withOpacity(0.7),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        viewCount,
                        style: const TextStyle(
                          color: AppColors.lightBody,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 8,
                        backgroundColor: AppColors.lightPrimary,
                        child: Icon(
                          Icons.person,
                          size: 10,
                          color: AppColors.n0,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          author,
                          style: const TextStyle(
                            color: AppColors.lightBody,
                            fontSize: 10,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}










