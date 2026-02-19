import 'package:flutter/material.dart';
import '../../../../shared/ui/widgets/custom_app_bar.dart'; // For icons if needed, or just material
import '../../../../core/theme/app_colors.dart';
import '../../../../features/notes/presentation/pages/note_detail_page.dart';

class FeedPostCard extends StatelessWidget {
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
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => NoteDetailPage(
              title: title,
              author: userName,
              date: timeAgo,
              description: description,
              likeCount: likes,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgDarkSecondary,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                const CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.primaryBlue,
                  child: Icon(Icons.person, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      userUniversity,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                const Icon(Icons.more_horiz, color: AppColors.textSecondary),
              ],
            ),
            const SizedBox(height: 12),

            // Content
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),

            // Attachments
            if (hasPdf)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.bgDarkPrimary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.picture_as_pdf, color: AppColors.statusError, size: 24),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$pdfPages Sayfa • PDF',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),

            // Footer Actions
            Row(
              children: [
                _buildAction(Icons.favorite, likes, isActive: true), // Example active
                const SizedBox(width: 16),
                _buildAction(Icons.bookmark, bookmarks),
                const Spacer(),
                Text(
                  'UPLOADED $timeAgo',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAction(IconData icon, String label, {bool isActive = false}) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: isActive ? AppColors.statusError : AppColors.textSecondary, // Heart is usually red if active
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
