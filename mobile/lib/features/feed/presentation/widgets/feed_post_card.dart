import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/shared/ui/layout/layout.dart'; 
import 'package:mobile/core/theme/app_colors.dart';
import '../../../../features/notes/presentation/pages/note_detail_page.dart';
import '../../../../features/community/presentation/pages/community_hub_page.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';
import '../../../../features/notes/presentation/providers/bookmark_provider.dart';
import '../../../../features/notes/presentation/providers/collection_provider.dart';
import '../widgets/save_note_sheet.dart';

class FeedPostCard extends ConsumerWidget {
  final String userName;
  final String userUniversity;
  final String title;
  final String description;
  final String timeAgo;
  final String likes;
  final String bookmarks;
  final bool hasImage;
  final String? imageUrl;
  final bool hasPdf;
  final String? pdfPages;
  final String? tag;
  final bool isHandwritten;
  final Color? tagColor;
  final String noteId;

  const FeedPostCard({
    super.key,
    required this.userName,
    required this.userUniversity,
    required this.title,
    required this.description,
    required this.timeAgo,
    required this.likes,
    required this.bookmarks,
    this.hasImage = false,
    this.imageUrl,
    this.hasPdf = false,
    this.pdfPages,
    this.tag,
    this.isHandwritten = false,
    this.tagColor,
    required this.noteId,
  });

  void _showCollectionSelector(BuildContext context, WidgetRef ref, String noteId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SaveNoteSheet(
        noteId: noteId,
        noteTitle: '', // Optional: pass title if available
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isBookmarked = ref.watch(bookmarkProvider.select((s) => s.bookmarkStatus[noteId] ?? false));

    return GestureDetector(
      onTap: () {
        MainWrapper.globalKey.currentState?.pushPage(
          NoteDetailPage(noteId: noteId, title: title, isSubPage: true),
          title: title,
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20, left: 16, right: 16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark
                ? AppColors.darkBorder.withOpacity(0.5)
                : AppColors.lightBorder,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(isDark ? 0.3 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  // Avatar
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              CommunityHubPage(communityName: userName),
                        ),
                      );
                    },
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: (tagColor ?? AppColors.lightPrimary).withOpacity(
                            0.1,
                          ),
                        ),
                        image: DecorationImage(
                          image: const NetworkImage(
                            'https://i.pravatar.cc/150?u=community',
                          ),
                          fit: BoxFit.cover,
                          colorFilter: isDark ? ColorFilter.mode(AppColors.black.withOpacity(0.2), BlendMode.darken) : null,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Community Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    CommunityHubPage(communityName: userName),
                              ),
                            );
                          },
                          child: Text(
                            userName,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? AppColors.darkHeading
                                  : AppColors.lightHeading,
                            ),
                          ),
                        ),
                        Text(
                          timeAgo,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.darkSubtle
                                : AppColors.lightSubtle,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Tag
                  if (tag != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: (tagColor ?? AppColors.lightPrimary).withOpacity(
                          0.08,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: (tagColor ?? AppColors.lightPrimary)
                              .withOpacity(0.15),
                        ),
                      ),
                      child: Text(
                        tag!.toUpperCase(),
                        style: TextStyle(
                          color: tagColor ?? AppColors.lightPrimary,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Divider
            Divider(
              height: 1,
              thickness: 1,
              color: isDark
                  ? AppColors.darkBorder.withOpacity(0.3)
                  : AppColors.lightBorder.withOpacity(0.5),
              indent: 16,
              endIndent: 16,
            ),

            // Content Section
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      height: 1.2,
                      color: isDark
                          ? AppColors.darkHeading
                          : AppColors.lightHeading,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: isDark
                          ? AppColors.darkSubtle
                          : AppColors.lightBody,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // Attachment Preview (PDF)
                  if (hasPdf) ...[
                    const SizedBox(height: 16),
                    Container(
                      height: 160,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkBackground
                            : AppColors.lightBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder,
                        ),
                        image: DecorationImage(
                          image: const NetworkImage(
                            'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?q=80&w=1000&auto=format&fit=crop',
                          ), // Placeholder for document texture
                          fit: BoxFit.cover,
                          opacity: isDark ? 0.3 : 0.4,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.black.withOpacity(0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkBorder
                                : AppColors.lightBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.picture_as_pdf,
                              color: AppColors.lightPrimary,
                              size: 32,
                            ),
                            const SizedBox(width: 12),
                            Flexible(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Calculus_IV_Notes.pdf',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? AppColors.darkHeading
                                          : AppColors.lightHeading,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '2.4 MB • $pdfPages Pages',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark
                                          ? AppColors.darkSubtle
                                          : AppColors.lightSubtle,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Footer Section
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkBorder.withOpacity(0.1)
                    : AppColors.lightBackground.withOpacity(0.5),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  // Likes
                  _buildActionButton(
                    context,
                    icon: Icons.favorite_border_rounded,
                    label: likes,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(width: 24),
                  // Comments
                  _buildActionButton(
                    context,
                    icon: Icons.chat_bubble_outline_rounded,
                    label: '45', // Placeholder
                    color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                  ),
                  const Spacer(),
                  // Bookmark
                  GestureDetector(
                    onTap: () {
                      _showCollectionSelector(context, ref, noteId);
                    },
                    child: Icon(
                      isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_outline,
                      color: isBookmarked 
                          ? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                          : (isDark ? AppColors.darkSubtle : AppColors.lightSubtle),
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Icon(icon, color: isDark 
              ? AppColors.darkSubtle 
              : AppColors.lightSubtle, size: 22),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isDark 
              ? AppColors.darkSubtle 
              : AppColors.lightSubtle,
          ),
        ),
      ],
    );
  }
}









