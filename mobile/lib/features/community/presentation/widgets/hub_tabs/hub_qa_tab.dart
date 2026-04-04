import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class HubQATab extends StatelessWidget {
  final bool isDark;
  const HubQATab({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(
            children: [
              _buildFilterChip('All Questions', active: true),
              _buildFilterChip('Unsolved'),
              _buildFilterChip('Solved'),
              _buildFilterChip('Most Recent'),
            ],
          ),
        ),

        // Q&A List
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24),
            children: [
              _buildQACard(
                'Understanding Wave-Particle Duality',
                "Can someone explain why the observer effect changes the outcome of the double-slit experiment? I'm confused about the wave collapse.",
                '12h ago',
                '24 replies',
                isSolved: true,
                theme: theme,
              ),
              const SizedBox(height: 16),
              _buildQACard(
                "Schrödinger's Cat and Superposition",
                "Is the cat actually in two states at once or is it just our lack of knowledge about the state? The math seems to suggest both.",
                '2h ago',
                '8 replies',
                isSolved: false,
                theme: theme,
              ),
              const SizedBox(height: 16),
              _buildQACard(
                'Entanglement and Information Transfer',
                "I'm struggling with the concept of non-locality. How can information be shared instantly across distances if nothing exceeds light speed?",
                '1d ago',
                '15 replies',
                isSolved: false,
                theme: theme,
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, {bool active = false}) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: active
            ? AppColors.lightPrimary
            : (isDark ? AppColors.darkSurface : AppColors.n0),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: active
              ? AppColors.lightPrimary
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: active
              ? AppColors.n0
              : (isDark ? AppColors.darkBody : AppColors.lightBody),
        ),
      ),
    );
  }

  Widget _buildQACard(
    String title,
    String body,
    String timeAgo,
    String replies, {
    bool isSolved = false,
    required ThemeData theme,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.n0,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.n950.withOpacity(isDark ? 0.2 : 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: isSolved
                          ? (isDark
                                ? AppColors.successPrimary.withOpacity(0.1)
                                : AppColors.successSoft)
                          : (isDark
                                ? AppColors.warningPrimary.withOpacity(0.1)
                                : AppColors.warningSoft),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isSolved ? Icons.check_circle : Icons.help_outline,
                          size: 14,
                          color: isSolved ? AppColors.successPrimary : AppColors.warningPrimary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isSolved ? 'SOLVED' : 'UNSOLVED',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: isSolved ? AppColors.successPrimary : AppColors.warningPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    timeAgo,
                    style: TextStyle(
                      fontSize: 10,
                      color: isDark
                          ? AppColors.darkSubtle
                          : AppColors.lightSubtle,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Icon(
                Icons.more_horiz,
                size: 20,
                color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.n0 : AppColors.lightHeading,
              letterSpacing: -0.2,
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
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _buildMiniAvatars(),
                  const SizedBox(width: 8),
                  Text(
                    replies,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.darkSubtle
                          : AppColors.lightSubtle,
                    ),
                  ),
                ],
              ),
              if (isSolved)
                TextButton.icon(
                  onPressed: () {},
                  icon: const Text(
                    'View Solution',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.lightPrimary,
                    ),
                  ),
                  label: const Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: AppColors.lightPrimary,
                  ),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.lightPrimary.withOpacity(0.1)
                        : AppColors.n100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Help Answer',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.lightPrimary,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniAvatars() {
    return SizedBox(
      width: 40,
      height: 24,
      child: Stack(
        children: [
          const CircleAvatar(
            radius: 12,
            backgroundImage: NetworkImage(
              'https://lh3.googleusercontent.com/aida-public/AB6AXuBAPOkmvB7SqZ7gBqNgqDjA_B8EzKBgBMw1Qv9JP3Z5uSFCETN74YY7jZ9z1ZlQxGiIbtI9sVNILXzgKjNd2Pg9cQ_uCAik9cE9JCliJpaoAPDb7HmUDn4Yz2ed7Lweygdvkg9xoyHfvnM9Ge__7MBXkqJL8-rKg-9lfFzEUiCxnho8tYMBnt7Mo0YzBKOwimJ_CvkdlHEqpJUDEWEpP5FJfryJi2liimcDt0pd1yQpzslHYYXczwFVnmzUoMFSe5KTBOjJ7arR-3QE',
            ),
          ),
          Positioned(
            left: 14,
            child: CircleAvatar(
              radius: 12,
              backgroundColor: isDark ? AppColors.darkSurface : AppColors.n0,
              child: const CircleAvatar(
                radius: 10,
                backgroundImage: NetworkImage(
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuBKxHtm4MqF12zwyxpKyDnawfw-oQDkIjRbwXCct--IMsiwOj4CY9ZC7xgQTN2m4grmOqlTDvQs9MOEWcQknSfdLCIeh0aO8stIXzTaQq-XEN4TP_7ngQVsZMWu4dhZpUsuISaJ-NdyUv5GFMD8a5WI8gZtLGE6VWkrr_LM7GMzx1U2PBD3yrN0PNOTzlPgp1xIioua_N3hVrRF3wjqwY_i5nS8WRk0Wr5L0k2C8BlAUB_Ien5O-V9i9NI2Oyw32QZuek0DH051iZDp',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}








