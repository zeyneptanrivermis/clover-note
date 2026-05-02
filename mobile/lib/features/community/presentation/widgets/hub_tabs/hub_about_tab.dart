import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../providers/community_provider.dart';
import '../../pages/community_members_page.dart';
import 'package:intl/intl.dart';

class HubAboutTab extends ConsumerWidget {
  final bool isDark;
  const HubAboutTab({super.key, required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(communityProvider);
    final community = state.selectedCommunity;

    if (community == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      children: [
        _buildSectionTitle('Topluluk Hakkında', theme),
        const SizedBox(height: 12),
        _buildCard(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAboutText(community.description),
              const SizedBox(height: 12),
              _buildAboutText(
                'Bu topluluk ${community.category} kategorisinde yer almaktadır.',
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
                'OLUŞTURULMA',
                _formatCreatedAt(community.createdAt),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(Icons.group, 'ÜYELER', '${community.memberCount}'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                Icons.trending_up,
                'AKTİVİTE',
                _activityLevel(community.memberCount),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        _buildSectionTitle('Topluluk Kuralları', theme),
        const SizedBox(height: 12),
        _buildRulesCard(state.rules, state.rulesLoading),
        const SizedBox(height: 24),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSectionTitle('Moderatörler', theme),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CommunityMembersPage(communityId: community.id),
                  ),
                );
              },
              child: Text(
                'Hepsini Gör',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.lightPrimary,
                ),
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
             if (state.members.isNotEmpty)
              ...state.members.where((m) => m.role >= 2).take(3).map((m) => _buildModeratorCard(
                m.userName,
                m.role == 4 ? 'Sahip' : (m.role == 3 ? 'Admin' : (m.role == 2 ? 'Mod' : 'Üye')),
                m.avatarUrl ?? '',
              )).toList(),
            _buildActionCard('Ekibe Katıl', 'Şimdi Başvur', Icons.add),
          ],
        ),
        const SizedBox(height: 100),
      ],
    );
  }

  String _formatCreatedAt(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('MMM yyyy', 'tr').format(date);
  }

  String _activityLevel(int memberCount) {
    if (memberCount >= 1000) return 'Çok Yüksek';
    if (memberCount >= 100) return 'Yüksek';
    if (memberCount >= 10) return 'Orta';
    return 'Düşük';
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

  Widget _buildRulesCard(List rules, bool loading) {
    if (loading) {
      return const Center(child: Padding(
        padding: EdgeInsets.all(24),
        child: CircularProgressIndicator(color: AppColors.brandPrimary),
      ));
    }

    if (rules.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
        ),
        child: Row(
          children: [
            Icon(Icons.rule_outlined, color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle, size: 20),
            const SizedBox(width: 12),
            Text(
              'Henüz kural eklenmemiş.',
              style: TextStyle(color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(
        children: List.generate(rules.length, (i) {
          final rule = rules[i];
          final isLast = i == rules.length - 1;
          return _buildRuleRow('${i + 1}', rule.ruleName, rule.ruleDescription, isLast: isLast);
        }),
      ),
    );
  }

  Widget _buildRuleRow(String index, String title, String body, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: isLast ? 0 : 1,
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
              color: isDark ? AppColors.brandPrimary.withOpacity(0.15) : AppColors.brandPrimarySoft,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                index,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.brandPrimary,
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
                    color: isDark ? AppColors.darkSubtle : AppColors.lightSubtle,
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
          CircleAvatar(
            radius: 18, 
            backgroundImage: avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
            child: avatarUrl.isEmpty ? const Icon(Icons.person, size: 18) : null,
          ),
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
