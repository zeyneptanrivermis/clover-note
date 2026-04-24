import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/base/base.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import '../providers/community_provider.dart';
import 'community_hub_page.dart';
import '../../domain/entities/community_entity.dart';

class CommunityDiscoveryPage extends ConsumerStatefulWidget {
  const CommunityDiscoveryPage({super.key});

  @override
  ConsumerState<CommunityDiscoveryPage> createState() => _CommunityDiscoveryPageState();
}

class _CommunityDiscoveryPageState extends ConsumerState<CommunityDiscoveryPage> {
  String _searchQuery = '';
  String _selectedCategory = 'Tüm Konular';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(communityProvider.notifier).fetchCommunities();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final state = ref.watch(communityProvider);

    return Container(
      color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      child: RefreshIndicator(
        onRefresh: () => ref.read(communityProvider.notifier).fetchCommunities(),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            const SliverAppBarSpacer(), // MainWrapper header boşluğu
            _buildSearchSection(isDark),
            if (state.isLoading && state.communities.isEmpty)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              _buildYourCommunitiesSection(
                isDark,
                state.communities.where((c) {
                  final userId = ref.watch(authProvider).user?.id;
                  return c.isJoined || c.ownerId == userId;
                }).toList(),
              ),
              _buildDiscoverHeader(isDark),
              _buildTopicFilters(isDark),
              _buildDiscoverList(isDark, _getFilteredCommunities(state.communities)),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchSection(bool isDark) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      sliver: SliverToBoxAdapter(
        child: SearchInput(
          hintText: 'Bir topluluk arayın...',
          onChanged: (val) => setState(() => _searchQuery = val),
        ),
      ),
    );
  }

  Widget _buildYourCommunitiesSection(bool isDark, List<CommunityEntity> joinedCommunities) {
    if (joinedCommunities.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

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
              itemCount: joinedCommunities.length,
              separatorBuilder: (context, index) => const SizedBox(width: 20),
              itemBuilder: (context, index) {
                final comm = joinedCommunities[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CommunityHubPage(
                          communityId: comm.id,
                          communityName: comm.name,
                          communityImage: comm.avatarUrl ?? '',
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
                                color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                                width: 2,
                              ),
                              image: comm.avatarUrl != null && comm.avatarUrl!.isNotEmpty
                                  ? DecorationImage(
                                      image: NetworkImage(comm.avatarUrl!),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                              color: isDark ? AppColors.darkSurface : AppColors.n100,
                            ),
                            child: comm.avatarUrl == null || comm.avatarUrl!.isEmpty
                                ? Icon(Icons.groups, color: isDark ? AppColors.darkSubtle : AppColors.lightBody)
                                : null,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        comm.name,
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
            final topic = topics[index];
            final isSelected = _selectedCategory == topic;
            return GestureDetector(
              onTap: () => setState(() => _selectedCategory = topic),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                      : (isDark ? AppColors.darkSurface : AppColors.n0),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                        : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  ),
                ),
                child: Center(
                  child: Text(
                    topic,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected
                          ? AppColors.n0
                          : (isDark ? AppColors.darkSubtle : AppColors.lightBody),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDiscoverList(bool isDark, List<CommunityEntity> communities) {
    if (communities.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Center(child: Text('Henüz topluluk bulunamadı.')),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.all(24),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final comm = communities[index];
          final gradientColors = _getGradientForCategory(comm.category);

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CommunityHubPage(
                    communityId: comm.id,
                    communityName: comm.name,
                    communityImage: comm.avatarUrl ?? '',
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
                      gradient: comm.bannerUrl == null || comm.bannerUrl!.isEmpty
                          ? LinearGradient(
                              colors: gradientColors,
                            )
                          : null,
                      image: comm.bannerUrl != null && comm.bannerUrl!.isNotEmpty
                          ? DecorationImage(
                              image: NetworkImage(comm.bannerUrl!),
                              fit: BoxFit.cover,
                            )
                          : null,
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
                                  comm.visibility.toUpperCase() == 'PUBLIC'
                                      ? Icons.public
                                      : Icons.lock,
                                  color: AppColors.n0,
                                  size: 12,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  comm.visibility.toUpperCase() == 'PUBLIC' ? 'HALKA AÇIK' : 'ÖZEL',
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
                                    color: isDark ? AppColors.darkSurface : AppColors.n0,
                                    width: 4,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  image: comm.avatarUrl != null && comm.avatarUrl!.isNotEmpty
                                      ? DecorationImage(
                                          image: NetworkImage(comm.avatarUrl!),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                  color: isDark ? AppColors.n800 : AppColors.n100,
                                ),
                                child: comm.avatarUrl == null || comm.avatarUrl!.isEmpty
                                    ? Icon(Icons.groups, color: isDark ? AppColors.darkSubtle : AppColors.lightBody)
                                    : null,
                              ),
                            ),
                            const Spacer(),
                            if (!comm.isJoined)
                              ElevatedButton(
                                onPressed: () {
                                  ref.read(communityProvider.notifier).joinCommunity(comm.id);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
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
                              )
                            else
                              OutlinedButton(
                                onPressed: () {
                                  // Go to hub
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => CommunityHubPage(
                                        communityId: comm.id,
                                        communityName: comm.name,
                                        communityImage: comm.avatarUrl ?? '',
                                      ),
                                    ),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                  ),
                                ),
                                child: Text(
                                  'Görüntüle',
                                  style: TextStyle(
                                    color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          comm.name,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          comm.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? AppColors.darkSubtle : AppColors.lightBody,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            _buildStatItem(
                              Icons.groups,
                              '${comm.memberCount} üye',
                              isDark,
                            ),
                            _buildStatItem(Icons.category, comm.category, isDark),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }, childCount: communities.length),
      ),
    );
  }

  List<CommunityEntity> _getFilteredCommunities(List<CommunityEntity> communities) {
    return communities.where((c) {
      final matchesSearch = c.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          c.description.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategory == 'Tüm Konular' || c.category == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  List<Color> _getGradientForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'mühendislik':
        return [AppColors.lightPrimary, AppColors.successPrimary];
      case 'tıp':
        return [AppColors.errorPrimary, AppColors.errorPrimary.withOpacity(0.7)];
      case 'işletme':
        return [AppColors.brandPrimary, AppColors.brandPrimaryHover];
      default:
        return [AppColors.n400, AppColors.n600];
    }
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
