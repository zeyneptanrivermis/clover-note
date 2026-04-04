import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';

class CommentsBottomSheet extends StatefulWidget {
  const CommentsBottomSheet({super.key});

  @override
  State<CommentsBottomSheet> createState() => _CommentsBottomSheetState();
}

class _CommentsBottomSheetState extends State<CommentsBottomSheet> {
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : AppColors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.2),
            blurRadius: 30,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Handle
          const SizedBox(height: 12),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? AppColors.white.withOpacity(0.1) : AppColors.black12,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 12, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Yorumlar',
                      style: GoogleFonts.lexend(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: isDark ? AppColors.white : AppColors.lightHeading,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      '24 toplam etkileÅŸim',
                      style: GoogleFonts.lexend(
                        fontSize: 12,
                        color: isDark ? AppColors.white38 : AppColors.black38,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  padding: EdgeInsets.zero,
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.white.withOpacity(0.05) : AppColors.black.withOpacity(0.03),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: isDark ? AppColors.white70 : AppColors.black54,
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              itemCount: 8,
              physics: const BouncingScrollPhysics(),
              separatorBuilder: (context, index) => const SizedBox(height: 28),
              itemBuilder: (context, index) {
                return _buildCommentItem(
                  author: index == 0 ? 'Dr. James Wilson' : 'Ã–ÄŸrenci ${index + 1}',
                  meta: '${index + 1}s Ã¶nce',
                  content: index == 0 
                      ? 'Bu notlar gerÃ§ekten hayat kurtarÄ±cÄ±. Ã–zellikle dalga fonksiyonlarÄ± kÄ±smÄ±ndaki gÃ¶rseller konuyu Ã§ok iyi pekiÅŸtirmiÅŸ.'
                      : 'Harika bir paylaÅŸÄ±m olmuÅŸ, teÅŸekkÃ¼rler! ğŸš€',
                  likes: '${12 - index}',
                  isDark: isDark,
                  hasReplies: index == 0,
                );
              },
            ),
          ),

          // Glassmorphic Input Field
          ClipRRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                ),
                decoration: BoxDecoration(
                  color: (isDark ? const Color(0xFF1E293B) : AppColors.white).withOpacity(0.85),
                  border: Border(
                    top: BorderSide(
                      color: isDark ? AppColors.white.withOpacity(0.05) : AppColors.black.withOpacity(0.05),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF6366F1).withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: const CircleAvatar(
                        radius: 17,
                        backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=me'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        decoration: BoxDecoration(
                          color: isDark 
                              ? AppColors.white.withOpacity(0.03) 
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: isDark ? AppColors.white.withOpacity(0.08) : AppColors.black.withOpacity(0.04),
                          ),
                        ),
                        child: TextField(
                          controller: _commentController,
                          style: GoogleFonts.lexend(
                            fontSize: 14,
                            color: isDark ? AppColors.white : AppColors.black,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            hintText: 'DÃ¼ÅŸÃ¼ncelerini paylaÅŸ...',
                            hintStyle: GoogleFonts.lexend(
                              color: isDark ? AppColors.white24 : AppColors.black26,
                              fontWeight: FontWeight.w500,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () {
                        if (_commentController.text.isNotEmpty) {
                          _commentController.clear();
                        }
                      },
                      child: Container(
                        height: 48,
                        width: 48,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF6366F1).withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.send_rounded,
                          color: AppColors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentItem({
    required String author,
    required String meta,
    required String content,
    required String likes,
    required bool isDark,
    bool hasReplies = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? AppColors.white10 : AppColors.black.withOpacity(0.05),
                  width: 1,
                ),
              ),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: isDark ? AppColors.white10 : AppColors.black.withOpacity(0.03),
                backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=$author'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        author,
                        style: GoogleFonts.lexend(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.white : AppColors.lightHeading,
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (author.contains('Dr.'))
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6366F1).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'MODERATÃ–R',
                            style: GoogleFonts.lexend(
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF6366F1),
                            ),
                          ),
                        ),
                    ],
                  ),
                  Text(
                    meta,
                    style: GoogleFonts.lexend(
                      fontSize: 11,
                      color: isDark ? AppColors.white38 : AppColors.black38,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.more_horiz_rounded,
              size: 20,
              color: isDark ? AppColors.white24 : AppColors.black12,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.only(left: 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                content,
                style: GoogleFonts.lexend(
                  fontSize: 14,
                  color: isDark ? AppColors.white.withOpacity(0.8) : AppColors.black87,
                  height: 1.5,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _interactionButton(
                    icon: Icons.favorite_rounded,
                    label: likes,
                    isSelected: int.parse(likes) > 10,
                    isDark: isDark,
                  ),
                  const SizedBox(width: 20),
                  _interactionButton(
                    icon: Icons.reply_rounded,
                    label: 'YanÄ±tla',
                    isDark: isDark,
                  ),
                ],
              ),
              if (hasReplies) ...[
                const SizedBox(height: 20),
                _buildReplyItem(
                  author: 'Merve Kayar',
                  meta: '1s Ã¶nce',
                  content: 'Kesinlikle katÄ±lÄ±yorum! Ã–zellikle Ã§ift yarÄ±k deneyi animasyonu harikaydÄ±.',
                  isDark: isDark,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _interactionButton({
    required IconData icon,
    required String label,
    bool isSelected = false,
    required bool isDark,
  }) {
    return GestureDetector(
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: isSelected 
                ? const Color(0xFF6366F1) 
                : (isDark ? AppColors.white38 : AppColors.black38),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.lexend(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isSelected 
                  ? const Color(0xFF6366F1) 
                  : (isDark ? AppColors.white38 : AppColors.black38),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReplyItem({
    required String author,
    required String meta,
    required String content,
    required bool isDark,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 2,
          height: 44,
          margin: const EdgeInsets.only(top: 4, bottom: 4),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFF6366F1).withOpacity(0.3),
                const Color(0xFF6366F1).withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(1),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=$author'),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    author,
                    style: GoogleFonts.lexend(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.white : AppColors.lightHeading,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    meta,
                    style: GoogleFonts.lexend(
                      fontSize: 10,
                      color: isDark ? AppColors.white38 : AppColors.black38,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                content,
                style: GoogleFonts.lexend(
                  fontSize: 13,
                  color: isDark ? AppColors.white.withOpacity(0.7) : AppColors.black87,
                  height: 1.4,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}









