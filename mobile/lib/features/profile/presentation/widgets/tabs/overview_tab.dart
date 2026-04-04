import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

import '../../../../../features/auth/data/models/enum_model.dart';

class OverviewTab extends StatefulWidget {
  final bool isDark;
  final List<int> interests;
  final List<String> interestNames;
  final List<EnumModel> allInterests;

  const OverviewTab({
    super.key, 
    required this.isDark,
    this.interests = const [],
    this.interestNames = const [],
    this.allInterests = const [],
  });

  @override
  State<OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<OverviewTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = widget.isDark;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('CONTRIBUTION STREAK'),
          const SizedBox(height: 16),
          _buildStreakCard(),
          const SizedBox(height: 24),
          
          _buildSectionHeader('Ä°LGÄ° ALANLARI'),
          const SizedBox(height: 12),
          if (widget.interests.isNotEmpty || widget.interestNames.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ...widget.interests.map((id) {
                  final interest = widget.allInterests.firstWhere(
                    (e) => e.id == id,
                    orElse: () => EnumModel(id: id, name: "Unknown ($id)"),
                  );
                  return _buildInterestChip(interest.name);
                }),
                ...widget.interestNames.map((name) => _buildInterestChip(name)),
              ],
            )
          else
            Text(
              'HenÃ¼z ilgi alanÄ± eklenmemiÅŸ.',
              style: TextStyle(
                fontSize: 13,
                color: widget.isDark ? AppColors.white.withOpacity(0.3) : AppColors.lightSubtle,
                fontStyle: FontStyle.italic,
              ),
            ),
          const SizedBox(height: 32),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSectionHeader('BADGES & ACHIEVEMENTS'),
              TextButton(
                onPressed: () {},
                child: const Text(
                  'VIEW ALL',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.lightPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 16,
            crossAxisSpacing: 12,
            childAspectRatio: 0.8,
            children: [
              _buildBadgeItem('Popular Author', Icons.edit_note, Colors.purple),
              _buildBadgeItem('100 Likes', Icons.favorite, Colors.orange),
              _buildBadgeItem(
                'Top Contributor',
                Icons.hub,
                AppColors.lightPrimary,
              ),
              _buildBadgeItem('First Note', Icons.menu_book, Colors.teal),
            ],
          ),
          const SizedBox(height: 32),

          _buildSectionHeader('FEATURED CONTENT'),
          const SizedBox(height: 16),
          _buildFeaturedCard(
            title: 'Homology Groups in Data Science',
            subtitle: 'Weekly Research Summary â€¢ Week 4',
            stats: '420  â€¢  56',
            likes: '1.2k',
            icon: Icons.description,
            color: AppColors.lightGreen.withOpacity(0.1),
            iconColor: AppColors.lightGreen,
          ),
          const SizedBox(height: 16),
          _buildFeaturedCard(
            title: 'Advanced Topology Cheat Sheet',
            subtitle: 'Exam preparation material for PhD',
            stats: '630  â€¢  124',
            likes: '890',
            icon: Icons.menu_book,
            color: Colors.green.shade50,
            iconColor: Colors.green,
            isGuide: true,
          ),
          const SizedBox(height: 120), // Bottom padding for nav bar
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: widget.isDark ? AppColors.white.withOpacity(0.5) : AppColors.lightSubtle,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildStreakCard() {
    final isDark = widget.isDark;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: isDark
              ? AppColors.white.withOpacity(0.05)
              : AppColors.lightSurface,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.local_fire_department,
                  color: Colors.orange,
                  size: 26,
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '12 Days',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: isDark ? AppColors.white : AppColors.darkSurface,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const Text(
                    'Current Streak',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.lightSubtle,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'BEST: 24',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: Colors.orange,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStreakDay('MON', 0.2),
              _buildStreakDay('TUE', 0.4),
              _buildStreakDay('WED', 0.6),
              _buildStreakDay('THU', 0.3),
              _buildStreakDay('FRI', 1.0, isToday: true),
              _buildStreakDay('SAT', 0.15),
              _buildStreakDay('SUN', 0.25),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStreakDay(String day, double progress, {bool isToday = false}) {
    return Column(
      children: [
        Container(
          height: 64,
          width: 34,
          decoration: BoxDecoration(
            color: widget.isDark ? AppColors.white.withOpacity(0.05) : const Color(0xFFF1F4F1),
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: progress,
            child: Container(
              decoration: BoxDecoration(
                color: isToday
                    ? AppColors.darkSurface
                    : AppColors.lightSubtle.withOpacity(0.5),
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          day,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isToday ? FontWeight.w900 : FontWeight.w700,
            color: isToday ? AppColors.darkSurface : AppColors.lightSubtle,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildBadgeItem(String label, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.8),
                color,
              ],
            ),
          ),
          child: Icon(icon, color: AppColors.white, size: 28),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.lightBody,
            height: 1.2,
          ),
          maxLines: 2,
        ),
      ],
    );
  }

  Widget _buildFeaturedCard({
    required String title,
    required String subtitle,
    required String stats,
    required String likes,
    required IconData icon,
    required Color color,
    required Color iconColor,
    bool isGuide = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: widget.isDark
              ? AppColors.white.withOpacity(0.05)
              : AppColors.lightSurface,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: iconColor, size: 24),
                const SizedBox(height: 4),
                Text(
                  isGuide ? 'GUIDE' : 'PDF',
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    color: iconColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: widget.isDark ? AppColors.white : AppColors.darkSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.pink.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isGuide ? Icons.bookmark : Icons.favorite,
                            color: isGuide
                                ? AppColors.lightPrimary
                                : Colors.pink,
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            likes,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: isGuide
                                  ? AppColors.lightPrimary
                                  : Colors.pink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.lightSubtle,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.bookmark_outline,
                      size: 14,
                      color: AppColors.lightSubtle,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      stats.split('â€¢')[0].trim(),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.lightSubtle,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.chat_bubble_outline,
                      size: 14,
                      color: AppColors.lightSubtle,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      stats.split('â€¢')[1].trim(),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.lightSubtle,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInterestChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.lightPrimary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppColors.lightPrimary.withOpacity(0.2)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.lightPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}









