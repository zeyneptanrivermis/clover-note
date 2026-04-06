import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../../../features/notes/presentation/pages/note_detail_page.dart';

class CompactNoteCard extends StatelessWidget {
  final String noteId;
  final String title;
  final String subtitle;
  final String likes;
  final String downloads;
  final bool hasImage;
  final String noteId;

  const CompactNoteCard({
    super.key,
    required this.noteId,
    required this.title,
    required this.subtitle,
    required this.likes,
    required this.downloads,
    this.hasImage = false,
    required this.noteId,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => NoteDetailPage(
              noteId: noteId,
              title: title,
              author: 'Ben', // Usually current user or mock
              date: '1 gün önce',
              description: 'Profilimden bu nota eriştim. $subtitle',
              likeCount: likes,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.lightBorder.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            // Thumbnail
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.darkBackground,
                borderRadius: BorderRadius.circular(12),
                image: hasImage
                    ? null // In real app: DecorationImage(image: NetworkImage(...), fit: BoxFit.cover)
                    : null,
              ),
              child: Center(
                child: Icon(
                  hasImage ? Icons.image : Icons.description,
                  color: AppColors.lightBody.withOpacity(0.5),
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.lightHeading,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.lightBody,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.favorite,
                        size: 12,
                        color: AppColors.lightBody,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        likes,
                        style: const TextStyle(
                          color: AppColors.lightBody,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.download,
                        size: 12,
                        color: AppColors.lightBody,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        downloads,
                        style: const TextStyle(
                          color: AppColors.lightBody,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Action
            IconButton(
              icon: Icon(Icons.more_vert, color: AppColors.lightBody),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}










