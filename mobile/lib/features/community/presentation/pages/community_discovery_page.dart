import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/base/base.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import 'package:mobile/features/auth/presentation/providers/auth_provider.dart';
import '../providers/community_provider.dart';
import 'community_hub_page.dart';
import '../../domain/entities/community_entity.dart';
import '../../../profile/presentation/widgets/tabs/communities_tab.dart';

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
      padding: const EdgeInsets.only(left: 24, right: 24, bottom: 16, top: 0),
      sliver: SliverToBoxAdapter(
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.n0,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.n950.withOpacity(isDark ? 0.2 : 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: 'Topluluk ara...',
                    hintStyle: TextStyle(
                      color: isDark ? AppColors.darkSubtle : AppColors.lightBody.withOpacity(0.5),
                      fontSize: 14,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                      size: 20,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () => _showFilterSheet(isDark),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.n0,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _selectedCategory != 'Tüm Konular'
                        ? AppColors.brandPrimary
                        : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  Icons.tune_rounded,
                  color: _selectedCategory != 'Tüm Konular'
                      ? AppColors.brandPrimary
                      : (isDark ? AppColors.white : AppColors.darkSurface),
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterSheet(bool isDark) {
    final topics = [
      'Tüm Konular',
      'Mühendislik',
      'İşletme',
      'Tıp',
      'Edebiyat',
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filtrele',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: isDark ? AppColors.white : AppColors.darkSurface,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: topics.map((topic) {
                final isSelected = _selectedCategory == topic;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedCategory = topic);
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.brandPrimary
                          : (isDark ? AppColors.darkSurface : AppColors.n50),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      topic,
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.white
                            : (isDark ? AppColors.white : AppColors.darkSurface),
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
          ],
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
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Topluluklarınız',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: isDark ? AppColors.white : AppColors.darkSurface,
                    letterSpacing: -0.5,
                  ),
                ),
                GestureDetector(
                  onTap: () => _showAllCommunitiesSheet(isDark),
                  child: const Text(
                    'Hepsini gör',
                    style: TextStyle(
                      color: AppColors.brandPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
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
              clipBehavior: Clip.none,
              itemCount: joinedCommunities.length,
              separatorBuilder: (context, index) => const SizedBox(width: 16),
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
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.brandPrimary,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.brandPrimary.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(2),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            image: comm.avatarUrl != null && comm.avatarUrl!.isNotEmpty
                                ? DecorationImage(
                                    image: NetworkImage(comm.avatarUrl!),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                            color: AppColors.brandPrimary.withOpacity(0.1),
                          ),
                          child: comm.avatarUrl == null || comm.avatarUrl!.isEmpty
                              ? const Icon(Icons.groups, color: AppColors.brandPrimary, size: 28)
                              : null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: 72,
                        child: Text(
                          comm.name,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isDark ? AppColors.white : AppColors.darkSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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

  void _showAllCommunitiesSheet(bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Text(
                        'Topluluklarım',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: isDark ? AppColors.white : AppColors.darkSurface,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: CommunitiesTab(isDark: isDark),
                  ),
                ),
              ],
            ),
          );
        },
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
                        if (comm.visibility.toUpperCase() != 'PUBLIC')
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
                                  const Icon(
                                    Icons.lock,
                                    color: AppColors.n0,
                                    size: 12,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'ÖZEL',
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
