import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/theme/app_colors.dart';
import '../../../../community/domain/entities/community_entity.dart';
import '../../../../community/presentation/pages/community_hub_page.dart';
import '../../../../community/presentation/providers/community_provider.dart';
import '../../../../auth/presentation/providers/auth_provider.dart';

class CommunitiesTab extends ConsumerStatefulWidget {
  final bool isDark;

  const CommunitiesTab({super.key, required this.isDark});

  @override
  ConsumerState<CommunitiesTab> createState() => _CommunitiesTabState();
}

class _CommunitiesTabState extends ConsumerState<CommunitiesTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(communityProvider);
      if (state.communities.isEmpty && !state.isLoading) {
        ref.read(communityProvider.notifier).fetchCommunities();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = widget.isDark;
    final communityState = ref.watch(communityProvider);
    final userId = ref.watch(authProvider).user?.id;

    // Only show communities where the user has a leadership role (Moderator=2, Admin=3, Owner=4)
    final myCommunities = communityState.communities.where((c) {
      return (c.userRole != null && c.userRole! >= 2) || c.ownerId == userId;
    }).toList();

    if (communityState.isLoading && communityState.communities.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (myCommunities.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.groups_outlined,
                size: 64,
                color: isDark ? AppColors.darkSubtle : AppColors.lightBody,
              ),
              const SizedBox(height: 16),
              Text(
                'Henüz bir topluluğa katılmadınız',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.darkHeading : AppColors.lightHeading,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.9,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: myCommunities.length,
        itemBuilder: (context, index) {
          final community = myCommunities[index];
          final role = switch (community.userRole) {
            4 => 'SAHİP',
            3 => 'YÖNETİCİ',
            2 => 'MODERATÖR',
            _ => community.ownerId == userId ? 'SAHİP' : 'ÜYE',
          };

          const tintColors = [
            Color(0xFFEEF2FF),
            Color(0xFFECFDF5),
            Color(0xFFFFFBEB),
            Color(0xFFFFF1F2),
            Color(0xFFEFF6FF),
            Color(0xFFF5F3FF),
          ];
          const textColors = [
            Color(0xFF4F46E5),
            Color(0xFF059669),
            Color(0xFFD97706),
            Color(0xFFE11D48),
            AppColors.lightPrimary,
            Color(0xFF7C3AED),
          ];
          final colorIndex = index % tintColors.length;

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CommunityHubPage(
                    communityId: community.id,
                    communityName: community.name,
                    communityImage: community.avatarUrl,
                  ),
                ),
              );
            },
            child: _buildCommunityCard(
              isDark: isDark,
              community: community,
              role: role,
              bgColor: tintColors[colorIndex],
              textColor: textColors[colorIndex],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCommunityCard({
    required bool isDark,
    required CommunityEntity community,
    required String role,
    required Color bgColor,
    required Color textColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? AppColors.white.withOpacity(0.05)
              : AppColors.lightSurface,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(18),
              image: community.avatarUrl != null && community.avatarUrl!.isNotEmpty
                  ? DecorationImage(
                      image: NetworkImage(community.avatarUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: community.avatarUrl == null || community.avatarUrl!.isEmpty
                ? Icon(Icons.groups, color: textColor)
                : null,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: isDark ? textColor.withOpacity(0.1) : bgColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              role,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            community.name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.white : AppColors.lightHeading,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            '${community.memberCount} ÜYELER',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.lightSubtle,
            ),
          ),
        ],
      ),
    );
  }
}
