import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

class OverviewTab extends StatefulWidget {
  final bool isDark;

  const OverviewTab({super.key, required this.isDark});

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
            subtitle: 'Weekly Research Summary • Week 4',
            stats: '420  •  56',
            likes: '1.2k',
            icon: Icons.description,
            color: AppColors.lightGreen.withOpacity(0.1),
            iconColor: AppColors.lightGreen,
          ),
          const SizedBox(height: 16),
          _buildFeaturedCard(
            title: 'Advanced Topology Cheat Sheet',
            subtitle: 'Exam preparation material for PhD',
            stats: '630  •  124',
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
        color: widget.isDark ? Colors.white.withOpacity(0.5) : AppColors.lightSubtle,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildStreakCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: widget.isDark
              ? Colors.white.withOpacity(0.05)
              : AppColors.lightSurface,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.local_fire_department,
                color: Colors.orange,
                size: 28,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '12 Days',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: widget.isDark ? Colors.white : AppColors.darkSurface,
                    ),
                  ),
                  const Text(
                    'Current Streak',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.lightSubtle,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'BEST: 24',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: Colors.orange,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStreakDay('MON', 0.3),
              _buildStreakDay('TUE', 0.5),
              _buildStreakDay('WED', 0.7),
              _buildStreakDay('THU', 0.4),
              _buildStreakDay('FRI', 1.0, isToday: true),
              _buildStreakDay('SAT', 0.2),
              _buildStreakDay('SUN', 0.1),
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
          height: 60,
          width: 32,
          decoration: BoxDecoration(
            color: AppColors.lightSurface,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: progress,
            child: Container(
              decoration: BoxDecoration(
                color: isToday
                    ? AppColors.lightPrimary
                    : AppColors.lightPrimary.withOpacity(0.4),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          day,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isToday ? FontWeight.w900 : FontWeight.w700,
            color: isToday ? AppColors.darkSurface : AppColors.lightSubtle,
          ),
        ),
      ],
    );
  }

  Widget _buildBadgeItem(String label, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withOpacity(0.7), color],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.lightSubtle,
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
        color: widget.isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: widget.isDark
              ? Colors.white.withOpacity(0.05)
              : AppColors.lightSurface,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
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
                          color: widget.isDark ? Colors.white : AppColors.darkSurface,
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
                      stats.split('•')[0].trim(),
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
                      stats.split('•')[1].trim(),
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
}
