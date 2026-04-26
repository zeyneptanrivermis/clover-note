import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../widgets/hub_tabs/hub_notes_tab.dart';
import '../widgets/hub_tabs/hub_qa_tab.dart';
import '../widgets/hub_tabs/hub_polls_tab.dart';
import '../widgets/hub_tabs/hub_about_tab.dart';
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

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (canPostStory) ...[
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: const Text('Story At'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickAndPostStory(context, community.id);
                  },
                ),
                const Divider(height: 1),
              ],
              ListTile(
                leading: const Icon(Icons.people_outline),
                title: const Text('Üyeleri Yönet'),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CommunityMembersPage(
                        communityId: community.id,
                      ),
                    ),
                  );
                },
              ),
              if (isAdminOrOwner) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: const Text('Topluluğu Düzenle'),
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
                ),
              ],
              if (isOwner) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  title: const Text('Topluluğu Sil',
                      style: TextStyle(color: Colors.redAccent)),
                  onTap: () {
                    Navigator.pop(ctx);
                    _confirmDelete(context, community.id);
                  },
                ),
              ],
            ],
          ),
        );
      },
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
                      _buildTab('Notlar', 0),
                      _buildTab('Soru-Cevap', 1),
                      _buildTab('Anketler', 2),
                      _buildTab('Hakkında', 3),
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
            HubNotesTab(isDark: isDark),
            HubQATab(isDark: isDark),
            HubPollsTab(isDark: isDark),
            HubAboutTab(isDark: isDark),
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
      floatingActionButton: _tabController.index == 2
          ? Padding(
              padding: const EdgeInsets.only(bottom: 70),
              child: FloatingActionButton.extended(
                onPressed: () {},
                backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                  side: BorderSide(
                    color: AppColors.lightPrimary.withOpacity(0.2),
                  ),
                ),
                icon: Icon(Icons.add_comment, color: AppColors.lightPrimary,
                  size: 20,
                ),
                label: const Text(
                  'Soru Sor',
                  style: TextStyle(
                    color: AppColors.lightPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            )
          : null,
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
