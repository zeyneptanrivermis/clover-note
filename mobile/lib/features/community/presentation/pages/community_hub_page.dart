import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../widgets/hub_tabs/hub_about_tab.dart';
import '../widgets/hub_tabs/hub_notes_tab.dart';
import '../widgets/hub_tabs/hub_repositories_tab.dart';
import '../widgets/hub_tabs/hub_feed_tab.dart';
import '../widgets/community_header.dart';
import '../providers/community_provider.dart';
import 'community_members_page.dart';
import 'community_management_page.dart';

class CommunityHubPage extends ConsumerStatefulWidget {
  final String communityId;
  final String communityName;
  final String? communityImage;

  const CommunityHubPage({
    super.key,
    required this.communityId,
    required this.communityName,
    this.communityImage,
  });

  @override
  ConsumerState<CommunityHubPage> createState() => _CommunityHubPageState();
}

class _CommunityHubPageState extends ConsumerState<CommunityHubPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(communityProvider.notifier).fetchCommunityDetail(widget.communityId);
      ref.read(communityProvider.notifier).fetchMembers(widget.communityId);
      ref.read(communityProvider.notifier).fetchRules(widget.communityId);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showMoreMenu(BuildContext context, bool isDark) {
    final state = ref.read(communityProvider);
    final community = state.selectedCommunity;
    if (community == null) return;

    final userId = ref.read(authProvider).user?.appUserId;
    final members = ref.read(communityProvider).members;
    final currentMember = members.where((m) => m.userId == userId).firstOrNull;
    final isOwner = community.ownerId == userId;
    final isAdminOrOwner = isOwner || (currentMember?.isAdminOrOwner ?? false);
    final canPostStory = isAdminOrOwner;

    final bgColor = isDark ? AppColors.darkShell : AppColors.n0;
    final labelColor = isDark ? AppColors.n0 : AppColors.n900;
    final subColor = isDark ? AppColors.n400 : AppColors.n500;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.black.withOpacity(0.45),
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        return Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.n400.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Community info header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        community.avatarUrl?.isNotEmpty == true
                            ? community.avatarUrl!
                            : 'https://images.unsplash.com/photo-1541339907198-e08759dfc3ef?q=80&w=200',
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.brandPrimary.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.groups_rounded, color: AppColors.brandPrimary, size: 22),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            community.name,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: labelColor,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${community.memberCount} üye • ${community.visibility}',
                            style: TextStyle(fontSize: 12, color: subColor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Main actions group
              Container(
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    if (canPostStory) ...[
                      _menuItem(
                        ctx: ctx,
                        icon: Icons.camera_alt_rounded,
                        iconBg: const Color(0xFF8B5CF6),
                        label: 'Story At',
                        sub: 'Topluluğa fotoğraf paylaş',
                        labelColor: labelColor,
                        subColor: subColor,
                        onTap: () {
                          Navigator.pop(ctx);
                          _pickAndPostStory(context, community.id);
                        },
                        showDivider: true,
                        isDark: isDark,
                      ),
                    ],
                    _menuItem(
                      ctx: ctx,
                      icon: Icons.people_alt_rounded,
                      iconBg: const Color(0xFF0EA5E9),
                      label: 'Üyeleri Yönet',
                      sub: '${community.memberCount} üye',
                      labelColor: labelColor,
                      subColor: subColor,
                      onTap: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CommunityMembersPage(communityId: community.id),
                          ),
                        );
                      },
                      showDivider: isAdminOrOwner,
                      isDark: isDark,
                    ),
                    if (isAdminOrOwner)
                      _menuItem(
                        ctx: ctx,
                        icon: Icons.tune_rounded,
                        iconBg: AppColors.brandPrimary,
                        label: 'Topluluğu Düzenle',
                        sub: 'Ayarlar ve görünüm',
                        labelColor: labelColor,
                        subColor: subColor,
                        onTap: () {
                          Navigator.pop(ctx);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CommunityManagementPage(
                                communityId: community.id,
                                community: community,
                              ),
                            ),
                          );
                        },
                        showDivider: false,
                        isDark: isDark,
                      ),
                  ],
                ),
              ),

              // Destructive group
              if (isOwner) ...[
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: _menuItem(
                    ctx: ctx,
                    icon: Icons.delete_rounded,
                    iconBg: AppColors.errorPrimary,
                    label: 'Topluluğu Sil',
                    sub: 'Bu işlem geri alınamaz',
                    labelColor: AppColors.errorPrimary,
                    subColor: AppColors.errorPrimary.withOpacity(0.6),
                    onTap: () {
                      Navigator.pop(ctx);
                      _confirmDelete(context, community.id);
                    },
                    showDivider: false,
                    isDark: isDark,
                  ),
                ),
              ],

              const SizedBox(height: 4),
            ],
          ),
        );
      },
    );
  }

  Widget _menuItem({
    required BuildContext ctx,
    required IconData icon,
    required Color iconBg,
    required String label,
    required String sub,
    required Color labelColor,
    required Color subColor,
    required VoidCallback onTap,
    required bool showDivider,
    required bool isDark,
  }) {
    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(icon, color: AppColors.white, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: labelColor,
                            letterSpacing: -0.1,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          sub,
                          style: TextStyle(fontSize: 12, color: subColor),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: isDark ? AppColors.n600 : AppColors.n300,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: 70,
            endIndent: 16,
            color: isDark ? AppColors.darkStroke : AppColors.n100,
          ),
      ],
    );
  }

  Future<void> _pickAndPostStory(BuildContext context, String communityId) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null || !mounted) return;

    final success = await ref.read(communityProvider.notifier).postStory(communityId, picked.path);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? 'Story paylaşıldı!' : 'Story paylaşılamadı.'),
        backgroundColor: success ? Colors.green : Colors.redAccent,
      ),
    );
  }

  void _confirmDelete(BuildContext context, String communityId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Topluluğu Sil'),
        content: const Text(
            'Bu topluluğu silmek istediğinizden emin misiniz? Bu işlem geri alınamaz.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await ref
                  .read(communityProvider.notifier)
                  .deleteCommunity(communityId);
              if (mounted) {
                if (success) {
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Topluluk silinemedi.')),
                  );
                }
              }
            },
            child: const Text('Sil',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String text, int index) {
    return AnimatedBuilder(
      animation: _tabController,
      builder: (context, _) {
        final isSelected = _tabController.index == index;
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Tab(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.brandPrimary.withOpacity(isDark ? 0.2 : 0.1)
                  : AppColors.transparent,
              borderRadius: BorderRadius.circular(24),
              border: isSelected
                  ? Border.all(color: AppColors.brandPrimary.withOpacity(0.2), width: 1)
                  : null,
            ),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected
                    ? AppColors.brandPrimary
                    : (isDark ? AppColors.white.withOpacity(0.5) : Colors.grey.shade600),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final state = ref.watch(communityProvider);
    final community = state.selectedCommunity;
    final userId = ref.watch(authProvider).user?.appUserId;
    final isOwner = community != null && community.ownerId == userId;
    final members = state.members;
    final currentMember = members.where((m) => m.userId == userId).firstOrNull;
    final isAdminOrOwner = isOwner || (currentMember?.isAdminOrOwner ?? false);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.white,
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: NestedScrollView(
        physics: const BouncingScrollPhysics(),
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: CommunityHeader(
                name: community?.name ?? widget.communityName,
                image: community?.avatarUrl ?? widget.communityImage ?? '',
                coverImage: community?.bannerUrl,
                storyUrl: community?.storyUrl,
                description: community?.description ?? 'Yükleniyor...',
                memberCount: '${community?.memberCount ?? 0} Üye',
                visibility: community?.visibility ?? '...',
                isJoined: community?.isJoined ?? false,
                showMoreButton: isAdminOrOwner,
                onBack: () => Navigator.pop(context),
                onMore: () => _showMoreMenu(context, isDark),
                onJoinTap: () {
                  if (community != null) {
                    if (community.isJoined) {
                      ref.read(communityProvider.notifier).leaveCommunity(community.id);
                    } else {
                      ref.read(communityProvider.notifier).joinCommunity(community.id);
                    }
                  }
                },
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                isDark: isDark,
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                    border: Border(
                      bottom: BorderSide(
                        color: isDark
                            ? AppColors.white.withOpacity(0.05)
                            : AppColors.lightBorder.withOpacity(0.5),
                        width: 1,
                      ),
                    ),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    dividerColor: Colors.transparent,
                    overlayColor: WidgetStateProperty.all(Colors.transparent),
                    indicator: UnderlineTabIndicator(
                      borderSide: const BorderSide(
                        color: AppColors.brandPrimary,
                        width: 2.0,
                      ),
                      insets: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    tabAlignment: TabAlignment.start,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                    tabs: [
                      _buildTab('Hakkında', 0),
                      _buildTab('Notlar', 1),
                      _buildTab('Depolar', 2),
                      _buildTab('Postlar', 3),
                    ],
                  ),
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            HubAboutTab(isDark: isDark),
            HubNotesTab(isDark: isDark, communityId: widget.communityId),
            HubRepositoriesTab(isDark: isDark, communityId: widget.communityId),
            HubFeedTab(isDark: isDark, communityId: widget.communityId),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 3,
        isHubOpen: false,
        onTap: (index) {
          if (Navigator.of(context).canPop()) {
            Navigator.popUntil(context, (route) => route.isFirst);
          }
          MainWrapper.globalKey.currentState?.switchToTab(index);
        },
        onAddTap: () {
          if (Navigator.of(context).canPop()) {
            Navigator.popUntil(context, (route) => route.isFirst);
          }
          MainWrapper.globalKey.currentState?.openHub();
        },
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate({required this.child, required this.isDark});

  final Widget child;
  final bool isDark;

  @override
  double get minExtent => 48;
  @override
  double get maxExtent => 48;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return true;
  }
}
