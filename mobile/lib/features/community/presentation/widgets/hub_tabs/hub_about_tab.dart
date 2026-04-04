import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

class HubAboutTab extends StatelessWidget {
  final bool isDark;
  const HubAboutTab({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      children: [
        _buildSectionTitle('About this Community', theme),
        const SizedBox(height: 12),
        _buildCard(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAboutText(
                'Welcome to the Quantum Physics hub! This community is dedicated to university students and researchers exploring the fascinating world of quantum mechanics. From the fundamental principles of wave-particle duality and the SchrÃ¶dinger equation to advanced topics like quantum entanglement, quantum computing, and field theory.',
              ),
              const SizedBox(height: 12),
              _buildAboutText(
                'Our goal is to foster collaborative learning through high-quality note sharing, exam preparation guides, and insightful academic discussions.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                Icons.calendar_today,
                'CREATED',
                'Sep 2023',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(Icons.description, 'TOTAL NOTES', '1.2k+'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(Icons.trending_up, 'ACTIVITY', 'High'),
            ),
          ],
        ),
        const SizedBox(height: 24),

        _buildSectionTitle('Community Rules', theme),
        const SizedBox(height: 12),
        _buildRulesCard(),
        const SizedBox(height: 24),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSectionTitle('Moderators', theme),
            Text(
              'View All',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.lightPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.2,
          children: [
            _buildModeratorCard(
              'Dr. Sarah Chen',
              'Lead Moderator',
              'https://lh3.googleusercontent.com/aida-public/AB6AXuDy830Qm8r4ZOxJ_ViWpn7OJCBac5UTfpLL0pabK3GhMxdQSreJWL2JQXk4vOQwT8CvJcnku5ZqhzzbcChSYoUh5dzbzqHN-I_xkTR92OaquE6UcPRv0naeX7DTpzIFx5KxsTuL95xADvg5ziwHUtGR7GL5yAH0vqdy1CI_1ixdO4Jvzivs7DtKJ2HO-a2-KZtZy9JGxzr1mp_aEfQtvXjZkfwZckObh_TQXSrtmBa61D8pSeVPACbmp9DmVexTkH4cbhj-Ye9l-NUk',
            ),
            _buildModeratorCard(
              'Marcus Thorne',
              'Assistant',
              'https://lh3.googleusercontent.com/aida-public/AB6AXuBAPOkmvB7SqZ7gBqNgqDjA_B8EzKBgBMw1Qv9JP3Z5uSFCETN74YY7jZ9z1ZlQxGiIbtI9sVNILXzgKjNd2Pg9cQ_uCAik9cE9JCliJpaoAPDb7HmUDn4Yz2ed7Lweygdvkg9xoyHfvnM9Ge__7MBXkqJL8-rKg-9lfFzEUiCxnho8tYMBnt7Mo0YzBKOwimJ_CvkdlHEqpJUDEWEpP5FJfryJi2liimcDt0pd1yQpzslHYYXczwFVnmzUoMFSe5KTBOjJ7arR-3QE',
            ),
            _buildModeratorCard(
              'Elena Rodriguez',
              'Community Mgr',
              'https://lh3.googleusercontent.com/aida-public/AB6AXuBKxHtm4MqF12zwyxpKyDnawfw-oQDkIjRbwXCct--IMsiwOj4CY9ZC7xgQTN2m4grmOqlTDvQs9MOEWcQknSfdLCIeh0aO8stIXzTaQq-XEN4TP_7ngQVsZMWu4dhZpUsuISaJ-NdyUv5GFMD8a5WI8gZtLGE6VWkrr_LM7GMzx1U2PBD3yrN0PNOTzlPgp1xIioua_N3hVrRF3wjqwY_i5nS8WRk0Wr5L0k2C8BlAUB_Ien5O-V9i9NI2Oyw32QZuek0DH051iZDp',
            ),
            _buildActionCard('Join Team', 'Apply Now', Icons.add),
          ],
        ),
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildSectionTitle(String title, ThemeData theme) {
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: isDark ? AppColors.white : AppColors.lightHeading,
      ),
    );
  }

  Widget _buildCard(Widget child) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: child,
    );
  }

  Widget _buildAboutText(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 14,
        color: isDark ? AppColors.darkBody : AppColors.lightBody,
        height: 1.6,
      ),
    );
  }

  Widget _buildStatCard(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.lightPrimary, size: 20),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.white : AppColors.lightHeading,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRulesCard() {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        children: [
          _buildRuleRow(
            '1',
            'Academic Integrity',
            'Always credit original authors when sharing research papers or external notes.',
          ),
          _buildRuleRow(
            '2',
            'Respectful Discourse',
            'Debate theories respectfully. No personal attacks or derogatory language.',
          ),
          _buildRuleRow(
            '3',
            'Relevant Content Only',
            'Posts must be related to physics, academia, or university life.',
          ),
        ],
      ),
    );
  }

  Widget _buildRuleRow(String index, String title, String body) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: index == '3' ? 0 : 1,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.lightPrimary.withOpacity(0.1)
                  : const Color(0xFFF1F5FF),
              shape: BoxShape.circle,
            ),
            child: Center(
                child: Text(
                  index,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.lightPrimary,
                  ),
                ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.white : AppColors.lightHeading,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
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
        ],
      ),
    );
  }

  Widget _buildModeratorCard(String name, String role, String avatarUrl) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 18, backgroundImage: NetworkImage(avatarUrl)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  role,
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark
                        ? AppColors.darkSubtle
                        : AppColors.lightSubtle,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(String title, String subtitle, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: isDark
                ? AppColors.darkBackground
                : Colors.grey[100],
            child: Icon(
              icon,
              size: 20,
              color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark
                        ? AppColors.darkSubtle
                        : AppColors.lightSubtle,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}









