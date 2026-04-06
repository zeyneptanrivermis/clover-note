import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/base/base.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'community_hub_page.dart';

class CommunityDiscoveryPage extends StatelessWidget {
  const CommunityDiscoveryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
<<<<<<< Updated upstream
          SliverPageLayout(),
=======
          const SliverAppBarSpacer(), // MainWrapper header boşluğu
>>>>>>> Stashed changes
          _buildSearchSection(isDark),
          _buildYourCommunitiesSection(isDark),
          _buildDiscoverHeader(isDark),
          _buildTopicFilters(isDark),
          _buildDiscoverList(isDark),
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }

  Widget _buildSearchSection(bool isDark) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      sliver: SliverToBoxAdapter(
        child: SearchInput(hintText: 'Bir topluluk arayın...'),
      ),
    );
  }

  Widget _buildYourCommunitiesSection(bool isDark) {
    final communities = [
      {
        'name': 'Physics',
        'image':
            'https://lh3.googleusercontent.com/aida-public/AB6AXuAlvXfvc1rDSp5ZCtq-MCEKN-wA4jm2cq0B4Dz8t4bs06T3ca39RRu5A3Vu5kpGXBnwk632CdluUNXniQmAy8LWuAZHrBMsbOn4yaNSdnw7wX_x7qacVAoJMRwSWqyFVypJ-cvr0f-TsO4_j2CxG6cbKLw7lAlptq9TB6cWIFV6ZBw-70NVVTnKtxfQkb_Mo10cyM1da4OoDRfbhqM9DdmpX-VjKeZ475f8nDCimg0-ZybxS1NQJgBoBqGx9ta6p8hOZ803od8x2xDL',
        'verified': true,
      },
      {
        'name': 'Law',
        'image':
            'https://lh3.googleusercontent.com/aida-public/AB6AXuArivFwVPP7asbU1IpcaWpuNKmWDkaERdyIVVg2MknirVMwbtg5tAKDSXlPAR1VGeqhDF0Np9FR3V6yIp94CEhjQ5dWuP95chV-YDJNdQNDX9hQK4sPKA8o8qaBx-lU7la6pC6klrpNQxZzlkZ54sgw7UtALsLWsnhdJbHZyodRuyfbqG1PBCdq4SuPslwdvrdOjaydbBeno07Gq5XPwIOqiTv_a2NIsc2rHGCQw7J5Ly-XXr1xn2YW-7bFBQauJpMMKMBtDO8tADVu',
        'verified': false,
      },
      {
        'name': 'CS',
        'image':
            'https://lh3.googleusercontent.com/aida-public/AB6AXuDmgGoRzOkJb5YWPFC-SrgjX5yEwqq0k_yttaWmUhJVFpIoVIKGOmXk-dElQjBJPhVKZ_A_VuAdytE4tOvjzy2tM5qervEBmTZ36Ct1KoTWdZGwO_Qg2n7yW4a54r_4jt_Nl28awEBM-qg67xAnaKdRGSXTPSwzB_1-FDlDgjzA8XVRXstqf7omPNSul5VUULXBX6GMl2CF8H9LeKWsDNxclNfiFkQ96esQXMC6acPflNhxslyFxpZ__rJtEEfUQ3Uxyw9b3tpD7dz4',
        'verified': true,
      },
      {
        'name': 'Art',
        'image':
            'https://lh3.googleusercontent.com/aida-public/AB6AXuDy830Qm8r4ZOxJ_ViWpn7OJCBac5UTfpLL0pabK3GhMxdQSreJWL2JQXk4vOQwT8CvJcnku5ZqhzzbcChSYoUh5dzbzqHN-I_xkTR92OaquE6UcPRv0naeX7DTpzIFx5KxsTuL95xADvg5ziwHUtGR7GL5yAH0vqdy1CI_1ixdO4Jvzivs7DtKJ2HO-a2-KZtZy9JGxzr1mp_aEfQtvXjZkfwZckObh_TQXSrtmBa61D8pSeVPACbmp9DmVexTkH4cbhj-Ye9l-NUk',
        'verified': false,
      },
      {
        'name': 'Math',
        'image':
            'https://lh3.googleusercontent.com/aida-public/AB6AXuBAPOkmvB7SqZ7gBqNgqDjA_B8EzKBgBMw1Qv9JP3Z5uSFCETN74YY7jZ9z1ZlQxGiIbtI9sVNILXzgKjNd2Pg9cQ_uCAik9cE9JCliJpaoAPDb7HmUDn4Yz2ed7Lweygdvkg9xoyHfvnM9Ge__7MBXkqJL8-rKg-9lfFzEUiCxnho8tYMBnt7Mo0YzBKOwimJ_CvkdlHEqpJUDEWEpP5FJfryJi2liimcDt0pd1yQpzslHYYXczwFVnmzUoMFSe5KTBOjJ7arR-3QE',
        'verified': false,
      },
    ];

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Topluluklarınız',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: Text(
                    'Hepsini gör',
                    style: TextStyle(
                      color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 100,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: communities.length,
              separatorBuilder: (context, index) => const SizedBox(width: 20),
              itemBuilder: (context, index) {
                final comm = communities[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CommunityHubPage(
                          communityName: comm['name'] as String,
                          communityImage: comm['image'] as String,
                        ),
                      ),
                    );
                  },
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: comm['verified'] as bool
                                    ? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                                    : AppColors.transparent,
                                width: 2,
                              ),
                              image: DecorationImage(
                                image: NetworkImage(comm['image'] as String),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          if (comm['verified'] as bool)
                            Positioned(
                              top: -2,
                              right: -2,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.darkPrimary : AppColors.successPrimary,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.verified_user,
                                  color: AppColors.n0,
                                  size: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        comm['name'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isDark ? AppColors.darkSubtle : AppColors.lightBody,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiscoverHeader(bool isDark) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
      sliver: SliverToBoxAdapter(
        child: Text(
          'Toplulukları Keşfet',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
          ),
        ),
      ),
    );
  }

  Widget _buildTopicFilters(bool isDark) {
    final topics = [
      'Tüm Konular',
      'Mühendislik',
      'İşletme',
      'Tıp',
      'Edebiyat',
    ];
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 40,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: topics.length,
          separatorBuilder: (context, index) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final isFirst = index == 0;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: isFirst
                    ? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                    : (isDark ? AppColors.darkSurface : AppColors.n0),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isFirst
                      ? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                      : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                ),
              ),
              child: Center(
                child: Text(
                  topics[index],
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isFirst ? FontWeight.bold : FontWeight.w500,
                    color: isFirst
                        ? AppColors.n0
                        : (isDark ? AppColors.darkSubtle : AppColors.lightBody),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDiscoverList(bool isDark) {
    final discoverData = [
      {
        'title': 'Organic Chemistry II',
        'type': 'PUBLIC',
        'members': '2.4b üye',
        'polls': '12 Aktif Anket',
        'questions': '85 Soru',
        'gradient': [AppColors.lightPrimary, AppColors.successPrimary],
        'image':
            'https://lh3.googleusercontent.com/aida-public/AB6AXuAmzjISsq9v6Y2s9sN7xP5ukODd1lPgQpT5aFJHa-EvXNPiW6JRfltzJplin00Nf-ukgwElNiWU67f-SuiBRst_12cmaPp3IldwB7BU93dfMMxVY4LBPe9p8-sxAJNtnQutnGcf9NKnuxSJCuPJ3GzGqzrTQbz-UjltspDhgAT0N0V6Z3I9dW3YxoyVrjXz4PbOEeDqsIQhJX5jwp8sZhnbpYYosK3GQcz0VbMhZlUDYKXSywtUjg8lqjEjJSOLdGSTg222Q4_AJDvi',
      },
      {
        'title': 'Macroeconomics 101',
        'type': 'PRIVATE',
        'members': '1.8b üye',
        'polls': '210 not',
        'questions': '45 Konu',
        'gradient': [AppColors.successPrimary, AppColors.brandPrimaryHover],
        'image':
            'https://lh3.googleusercontent.com/aida-public/AB6AXuBKxHtm4MqF12zwyxpKyDnawfw-oQDkIjRbwXCct--IMsiwOj4CY9ZC7xgQTN2m4grmOqlTDvQs9MOEWcQknSfdLCIeh0aO8stIXzTaQq-XEN4TP_7ngQVsZMWu4dhZpUsuISaJ-NdyUv5GFMD8a5WI8gZtLGE6VWkrr_LM7GMzx1U2PBD3yrN0PNOTzlPgp1xIioua_N3hVrRF3wjqwY_i5nS8WRk0Wr5L0k2C8BlAUB_Ien5O-V9i9NI2Oyw32QZuek0DH051iZDp',
      },
    ];

    return SliverPadding(
      padding: const EdgeInsets.all(24),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final data = discoverData[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CommunityHubPage(
                    communityName: data['title'] as String,
                    communityImage: data['image'] as String,
                  ),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.n0,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.n950.withOpacity(isDark ? 0.3 : 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: data['gradient'] as List<Color>,
                      ),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 12,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.n0.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  data['type'] == 'PUBLIC'
                                      ? Icons.public
                                      : Icons.lock,
                                  color: AppColors.n0,
                                  size: 12,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  data['type'] == 'PUBLIC' ? 'HALKA AÇIK' : 'ÖZEL',
                                  style: TextStyle(
                                    color: AppColors.n0,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Transform.translate(
                              offset: const Offset(0, -32),
                              child: Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: AppColors.n0,
                                    width: 4,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  image: DecorationImage(
                                    image: NetworkImage(
                                      data['image'] as String,
                                    ),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            const Spacer(),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CommunityHubPage(
                                      communityName: data['title'] as String,
                                      communityImage: data['image'] as String,
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                               backgroundColor: isDark ? AppColors.n800 : AppColors.n0,
                                foregroundColor: AppColors.n0,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                              ),
                              child: const Text(
                                'Katıl',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          data['title'] as String,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            _buildStatItem(
                              Icons.groups,
                              data['members'] as String,
                              isDark,
                            ),
                            _buildStatItem(Icons.poll, data['polls'] as String, isDark),
                            _buildStatItem(
                              Icons.quiz,
                              data['questions'] as String,
                              isDark,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }, childCount: discoverData.length),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label, bool isDark) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: isDark ? AppColors.darkSubtle : AppColors.lightBody),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? AppColors.darkSubtle : AppColors.lightBody,
          ),
        ),
      ],
    );
  }
}









