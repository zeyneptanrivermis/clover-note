import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../../../comments/presentation/widgets/comments_bottom_sheet.dart';

class HubFeedTab extends StatelessWidget {
  final bool isDark;
  const HubFeedTab({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      children: [
        // Pinned Announcement
        _buildPinnedAnnouncement(context, theme),
        const SizedBox(height: 24),

        // Feed Post 1
        _buildPostCard(
          context,
          'Dr. Sarah Chen',
          '15m ago â€¢ Moderator',
          'Just uploaded the visualization for the double-slit experiment. It helps understand the probability waves much better! Check the Notes tab.',
          imageUrl:
              'https://lh3.googleusercontent.com/aida-public/AB6AXuDmgGoRzOkJb5YWPFC-SrgjX5yEwqq0k_yttaWmUhJVFpIoVIKGOmXk-dElQjBJPhVKZ_A_VuAdytE4tOvjzy2tM5qervEBmTZ36Ct1KoTWdZGwO_Qg2n7yW4a54r_4jt_Nl28awEBM-qg67xAnaKdRGSXTPSwzB_1-FDlDgjzA8XVRXstqf7omPNSul5VUULXBX6GMl2CF8H9LeKWsDNxclNfiFkQ96esQXMC6acPflNhxslyFxpZ__rJtEEfUQ3Uxyw9b3tpD7dz4',
          likes: '124',
          comments: '18',
          theme: theme,
        ),
        const SizedBox(height: 16),

        // Question Card
        _buildQuestionCard(
          'Question',
          'Can someone explain entanglement in simpler terms?',
          'I\'m struggling with the concept of non-locality. How can information be shared instantly across distances?',
          8,
          theme,
        ),
      ],
    );
  }

  Widget _buildPinnedAnnouncement(BuildContext context, ThemeData theme) {
    return Container(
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
                child: const Icon(
                  Icons.campaign,
                  color: AppColors.white,
                  size: 20,
                ),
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
                          'PINNED ANNOUNCEMENT',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.lightPrimary,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          '2h ago',
                          style: TextStyle(
                            fontSize: 10,
                            color: isDark
                                ? AppColors.darkSubtle
                                : AppColors.lightSubtle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Exam Prep: SchrÃ¶dingerâ€™s Equation',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.white : AppColors.lightHeading,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'The collaborative study guide for the upcoming midterm is now live. Please add your notes to section 3.2...',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? AppColors.darkBody
                            : AppColors.lightBody,
                      ),
                    ),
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
    );
  }

  Widget _buildPostCard(
    BuildContext context,
    String author,
    String meta,
    String content, {
    String? imageUrl,
    String? likes,
    String? comments,
    required ThemeData theme,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(isDark ? 0.2 : 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage: NetworkImage(
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuDy830Qm8r4ZOxJ_ViWpn7OJCBac5UTfpLL0pabK3GhMxdQSreJWL2JQXk4vOQwT8CvJcnku5ZqhzzbcChSYoUh5dzbzqHN-I_xkTR92OaquE6UcPRv0naeX7DTpzIFx5KxsTuL95xADvg5ziwHUtGR7GL5yAH0vqdy1CI_1ixdO4Jvzivs7DtKJ2HO-a2-KZtZy9JGxzr1mp_aEfQtvXjZkfwZckObh_TQXSrtmBa61D8pSeVPACbmp9DmVexTkH4cbhj-Ye9l-NUk',
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    author,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.white : AppColors.lightHeading,
                    ),
                  ),
                  Text(
                    meta,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? AppColors.darkSubtle
                          : AppColors.lightSubtle,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? AppColors.darkBody : AppColors.lightBody,
              height: 1.5,
            ),
          ),
          if (imageUrl != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                imageUrl,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              _buildActionButton(Icons.thumb_up_outlined, likes ?? '0'),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: AppColors.transparent,
                    builder: (context) => const CommentsBottomSheet(),
                  );
                },
                child: _buildActionButton(
                  Icons.chat_bubble_outline,
                  comments ?? '0',
                ),
              ),
              const Spacer(),
              Icon(
                Icons.share_outlined,
                size: 20,
                color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(
    String tag,
    String title,
    String body,
    int answers,
    ThemeData theme,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(isDark ? 0.2 : 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.amber.withOpacity(0.1)
                  : const Color(0xFFFFF3CD),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              tag.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.amber : const Color(0xFF856404),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.white : AppColors.lightHeading,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? AppColors.darkBody : AppColors.lightBody,
              height: 1.5,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 60,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: AppColors.lightPrimary,
                      child: Text(
                        'S',
                        style: TextStyle(fontSize: 10, color: AppColors.white),
                      ),
                    ),
                    Positioned(
                      left: 14,
                      child: const CircleAvatar(
                        radius: 12,
                        backgroundColor: Colors.green,
                        child: Text(
                          'M',
                          style: TextStyle(fontSize: 10, color: AppColors.white),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 28,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkBackground
                              : Colors.grey[200],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkSurface
                                : AppColors.white,
                            width: 2,
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            '+5',
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$answers Answers',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.lightPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}









