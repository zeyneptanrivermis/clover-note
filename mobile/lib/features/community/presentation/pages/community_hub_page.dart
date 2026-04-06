import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/shared/ui/layout/layout.dart';
import '../../../../features/navigation/presentation/pages/main_wrapper.dart';
import '../widgets/hub_tabs/hub_feed_tab.dart';
import '../widgets/hub_tabs/hub_notes_tab.dart';
import '../widgets/hub_tabs/hub_qa_tab.dart';
import '../widgets/hub_tabs/hub_polls_tab.dart';
import '../widgets/hub_tabs/hub_about_tab.dart';
import '../widgets/community_header.dart';

class CommunityHubPage extends StatefulWidget {
  final String communityName;
  final String? communityImage;

  const CommunityHubPage({
    super.key,
    this.communityName = 'Physics Community',
    this.communityImage,
  });

  @override
  State<CommunityHubPage> createState() => _CommunityHubPageState();
}

class _CommunityHubPageState extends State<CommunityHubPage>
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
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildTab(String text, int index, bool isDark) {
    return AnimatedBuilder(
      animation: _tabController,
      builder: (context, _) {
        final isSelected = _tabController.index == index;

        return Tab(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? (isDark
                      ? AppColors.brandPrimary.withOpacity(0.15)
                      : AppColors.brandPrimary.withOpacity(0.1))
                  : AppColors.transparent,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Text(
              text,
              style: TextStyle(
                color: isSelected
                    ? (isDark ? AppColors.brandPrimary : AppColors.brandPrimary)
                    : (isDark ? AppColors.white.withOpacity(0.5) : Colors.grey),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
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
                name: widget.communityName.isEmpty ? 'Topluluk' : widget.communityName,
                image: widget.communityImage ?? '',
                description: 'Kuantum mekaniğinin temellerini keşfediyoruz.',
                onBack: () => Navigator.pop(context),
                onMore: () {},
                onJoinTap: () {},
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                isDark: isDark,
                child: Container(
                  color: isDark ? AppColors.darkBackground : AppColors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  overlayColor: WidgetStateProperty.all(AppColors.transparent),
                  splashFactory: NoSplash.splashFactory,
                  indicatorColor: isDark ? AppColors.brandPrimary : AppColors.brandPrimary,
                  indicatorWeight: 2,
                  dividerColor: AppColors.transparent,
                  tabAlignment: TabAlignment.start,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                  tabs: [
                    _buildTab('Notlar', 0, isDark),
                    _buildTab('Soru-Cevap', 1, isDark),
                    _buildTab('Anketler', 2, isDark),
                    _buildTab('Hakkında', 3, isDark),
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
          Navigator.popUntil(context, (route) => route.isFirst);
          MainWrapper.globalKey.currentState?.switchToTab(index);
        },
        onAddTap: () {
          Navigator.popUntil(context, (route) => route.isFirst);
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








